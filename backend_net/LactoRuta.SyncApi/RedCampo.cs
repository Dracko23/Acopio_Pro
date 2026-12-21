using LactoRuta.SyncApi.Data;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using System.Text.Json.Nodes;

internal static partial class JornadaApi
{
    private sealed record RedRequest(string Org, string User, string Farm, long Cursor, JsonObject? Evento);

    // El contenido comunitario se comparte entre fincas de una misma organización.
    private static async Task<IResult> Red(HttpContext ctx, ApplicationDbContext db, RedRequest req, CancellationToken ct)
    {
        var a = Authenticate(ctx);
        if (a is null) return Results.Unauthorized();
        if (a.User != req.User || a.Org != req.Org || a.Farm != req.Farm) return Results.StatusCode(403);
        await using var cn = new NpgsqlConnection(db.Database.GetConnectionString());
        await cn.OpenAsync(ct);
        await using var tx = await cn.BeginTransactionAsync(ct);
        NpgsqlCommand Q(string sql) {
            var cmd = new NpgsqlCommand(sql, cn, tx);
            cmd.Parameters.AddWithValue("org", a.Org);
            cmd.Parameters.AddWithValue("autor", a.User);
            return cmd;
        }
        // Serializar también la asignación de secuencias para no saltar confirmaciones tardías.
        await using (var init = Q(@"SELECT pg_advisory_xact_lock(hashtext(@org));
            CREATE TABLE IF NOT EXISTS red_campo_v7(
             numero bigserial, org text, autor text NOT NULL, id uuid, padre uuid NOT NULL,
             tipo text NOT NULL, valor jsonb NOT NULL, PRIMARY KEY(org,id));
            CREATE INDEX IF NOT EXISTS red_lectura ON red_campo_v7(org,numero);
            CREATE UNIQUE INDEX IF NOT EXISTS red_util ON red_campo_v7(org,padre,autor) WHERE tipo='util'"))
            await init.ExecuteNonQueryAsync(ct);
        if(req.Evento is { } e) {
            try {
                var tipo = Str(e,"tipo");
                if (!Guid.TryParseExact(Str(e,"id"),"D",out var id) ||
                    !Guid.TryParseExact(Str(e,"padre"),"D",out var padre) ||
                    tipo is not ("post" or "comentario" or "util" or "denuncia" or "borrar")) return Results.BadRequest();
                var fields = "tipo id padre " + (tipo switch {
                    "post" => "alias tema texto municipio comunidad departamento formato fecha lat lon media",
                    "comentario" => "alias texto fecha",
                    "denuncia" => "texto", _=>""});
                if(e.Any(p=>!fields.Split(' ').Contains(p.Key)))return Results.BadRequest();
                if(tipo is "comentario" or "post") {
                    if (Str(e,"alias").Length is <1 or >80 || Str(e,"texto").Length is <4 or >1500 ||
                        e["fecha"] is null || Num(e,"fecha") is <0 or >4102444800000) return Results.BadRequest();
                }
                if(tipo=="post") {
                    if(padre!=id || new[]{"municipio","tema","comunidad","departamento"}.Any(k=>Str(e,k).Length is <1 or >80))
                        return Results.BadRequest();
                    foreach(var k in new[]{"lat","lon"}) if(e[k]!=null) {
                        var v=Num(e,k);
                        if(Math.Abs(v)>(k=="lat"?90:180))return Results.BadRequest();
                        e[k]=Math.Round(v,1);
                    }
                    if(e["media"]!=null || e["formato"]!=null) {
                        var b=Convert.FromBase64String(Str(e,"media"));
                        if(b.Length is <12 or >12582912)return Results.BadRequest();
                        if(Str(e,"formato")=="foto") {
                            if(b[0]!=255||b[1]!=216)return Results.BadRequest();
                        } else if(Str(e,"formato")!="video" || !b.AsSpan(4,4).SequenceEqual("ftyp"u8))return Results.BadRequest();
                    }
                } else {
                    await using var find=Q("SELECT autor FROM red_campo_v7 WHERE org=@org AND id=@p AND tipo='post'");
                    find.Parameters.AddWithValue("p",padre);
                    var owner=await find.ExecuteScalarAsync(ct) as string;
                    if(tipo=="borrar" && owner!=null && owner!=a.User && a.Role!="administrador")return Results.StatusCode(403);
                    if(tipo=="denuncia" && Str(e,"texto").Length is <1 or >180)return Results.BadRequest();
                    if(owner==null && tipo!="borrar")return Results.Ok(new {eventos=Array.Empty<object>(),retirada=true});
                    if(tipo=="borrar") {
                        await using var erase=Q("DELETE FROM red_campo_v7 WHERE org=@org AND padre=@p AND tipo!='borrar'");
                        erase.Parameters.AddWithValue("p",padre);
                        await erase.ExecuteNonQueryAsync(ct);
                    }
                }
                await using var save=Q(@"INSERT INTO red_campo_v7(org,autor,id,padre,tipo,valor)
                      SELECT @org,@autor,@id,@p,@t,CAST(@val AS jsonb) WHERE NOT EXISTS
                      (SELECT 1 FROM red_campo_v7 WHERE org=@org AND padre=@p AND tipo='borrar') ON CONFLICT DO NOTHING");
                save.Parameters.AddWithValue("id",id);
                save.Parameters.AddWithValue("p",padre);
                save.Parameters.AddWithValue("t",tipo);
                save.Parameters.AddWithValue("val",e.ToJsonString());
                await save.ExecuteNonQueryAsync(ct);
            }catch(Exception ex) when(ex is FormatException or InvalidOperationException or OverflowException or ArgumentException) {
                return Results.BadRequest();
            }
        }
        await using var read=Q(@"SELECT numero,valor,autor=@autor FROM red_campo_v7 WHERE org=@org AND numero>@n
             AND (tipo!='denuncia' OR @admin) ORDER BY numero LIMIT 1");
        read.Parameters.AddWithValue("n",req.Cursor);
        read.Parameters.AddWithValue("admin",a.Role=="administrador");
        var eventos=new List<object>();
        await using(var rows=await read.ExecuteReaderAsync(ct))
            while(await rows.ReadAsync(ct))eventos.Add(new {numero=rows.GetInt64(0),valor=JsonNode.Parse(rows.GetString(1)),mio=rows.GetBoolean(2)});
        await tx.CommitAsync(ct);
        return Results.Ok(new {eventos});
    }
}
