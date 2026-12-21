using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Nodes;
using LactoRuta.SyncApi.Data;
using Microsoft.EntityFrameworkCore;
using Npgsql;

internal static partial class JornadaApi
{
    private sealed record Account(string User, string Org, string Farm, string Role) { public bool Red => true; }

    private static Account? Authenticate(HttpContext ctx)
    {
        var header = ctx.Request.Headers.Authorization.ToString();
        if (!header.StartsWith("Bearer ", StringComparison.Ordinal) || header.Length < 39 || header.Length > 512) return null;
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(header[7..]));
        foreach (var key in ctx.RequestServices.GetRequiredService<IConfiguration>().GetSection("Accounts").GetChildren())
        {
            if (key["Sha256"] is not {Length:64} digest || !digest.All(Uri.IsHexDigit) ||
                !CryptographicOperations.FixedTimeEquals(hash, Convert.FromHexString(digest))) continue;
            var a = new Account(key["User"]??"",key["Org"]??"",key["Farm"]??"",key["Role"]??"");
            if (new[]{a.User,a.Org,a.Farm}.All(v => !string.IsNullOrWhiteSpace(v)) &&
                a.Role is "productor" or "acopiador" or "centro" or "queseria" or "administrador") return a;
        }
        return null;
    }

    public static void MapJornada(this WebApplication app)
    {
        var api = app.MapGroup("/api/v62");
        api.MapGet("/sesion", (HttpContext ctx) => Authenticate(ctx) is { } a ? Results.Ok(a) : Results.Unauthorized());
        api.MapPost("/jornada", Exchange);
        api.MapPost("/foto", Photo);
        api.MapPost("/red", Red);
    }

    private sealed record PhotoRequest(string Org,string Farm,string User,string Key,int Rev,byte[]? Bytes);

    // Una foto por petición. El servidor devuelve el contenido solo si cambió la revisión.
    private static async Task<IResult> Photo(HttpContext ctx,ApplicationDbContext db,PhotoRequest req,CancellationToken ct){
        var a=Authenticate(ctx);
        if(a==null)return Results.Unauthorized();
        if(req.Org!=a.Org||req.Farm!=a.Farm||req.User!=a.User)return Results.StatusCode(403);
        var parts=(req.Key??"").Split(':');
        if(parts.Length!=2||!Guid.TryParseExact(parts[1],"D",out _)||req.Rev<0)return Results.BadRequest();
        var type=parts[0]=="arete"?"animal":parts[0];
        if(type is not ("animal" or "pago" or "recepcion")||
           type=="animal" && a.Role is not ("productor" or "administrador")||
           type=="pago" && a.Role is "acopiador" or "queseria" ||
           req.Bytes!=null && !CanWrite(a.Role,type))return Results.StatusCode(403);
        if(req.Bytes!=null && (req.Bytes.Length is <4 or >6000000||req.Bytes[0]!=255||req.Bytes[1]!=216))return Results.BadRequest();
        await using var cn=new NpgsqlConnection(db.Database.GetConnectionString());
        await cn.OpenAsync(ct);
        await using var tx=await cn.BeginTransactionAsync(ct);
        NpgsqlCommand Q(string sql){
            var cmd=new NpgsqlCommand(sql,cn,tx);
            cmd.Parameters.AddWithValue("o",a.Org);
            cmd.Parameters.AddWithValue("f",a.Farm);
            cmd.Parameters.AddWithValue("k",req.Key!);
            return cmd;
        }
        await using var parent=Q("SELECT datos ? @id FROM jornadas_v62 WHERE org=@o AND finca=@f FOR UPDATE");
        parent.Parameters.AddWithValue("id",type+"/"+parts[1]);
        if(await parent.ExecuteScalarAsync(ct) is not true)return Results.Conflict();
        await using(var init=Q("CREATE TABLE IF NOT EXISTS fotos_v62(org text,finca text,clave text,revision integer NOT NULL,foto bytea NOT NULL,PRIMARY KEY(org,finca,clave))"))await init.ExecuteNonQueryAsync(ct);
        await using var read=Q("SELECT revision, foto FROM fotos_v62 WHERE org=@o AND finca=@f AND clave=@k");
        var rev=0;byte[]? bytes=null;
        await using(var reader=await read.ExecuteReaderAsync(ct)){
            if(await reader.ReadAsync(ct)){rev=reader.GetInt32(0);bytes=reader.GetFieldValue<byte[]>(1);}
        }
        if(req.Bytes!=null && (bytes==null||!bytes.SequenceEqual(req.Bytes))){
            if(req.Rev!=rev)return Results.Conflict();
            await using var write=Q("INSERT INTO fotos_v62 VALUES(@o,@f,@k,@v,@b) ON CONFLICT(org,finca,clave) DO UPDATE SET foto=@b,revision=@v");
            write.Parameters.AddWithValue("v",++rev);write.Parameters.AddWithValue("b",req.Bytes);
            await write.ExecuteNonQueryAsync(ct);
        }
        await tx.CommitAsync(ct);
        return Results.Ok(new {rev,bytes=req.Bytes==null&&req.Rev!=rev?bytes:null});
    }

    private static bool CanWrite(string role,string type) => type switch {
        "animal" or "ordeno" or "declaracion" => role is "productor" or "administrador",
        "recepcion" => role is "acopiador" or "centro" or "queseria" or "administrador",
        "cuenta" or "pago" => role is "productor" or "centro" or "administrador",
        _ => false
    };

    // Una transacción por finca. Las revisiones se comparan por registro.
    private static async Task<IResult> Exchange(HttpContext ctx, ApplicationDbContext db, JsonObject body, CancellationToken ct)
    {
        var a=Authenticate(ctx);
        if (a==null) return Results.Unauthorized();
        try {
            if (Str(body,"org")!=a.Org || Str(body,"farm")!=a.Farm || Str(body,"user")!=a.User) return Results.StatusCode(403);
            if (body["changes"] is not JsonArray changes || changes.Count>5000) return Results.BadRequest();
            if (!db.Database.IsNpgsql()) return Results.StatusCode(503);
            await using var cn=new NpgsqlConnection(db.Database.GetConnectionString());
            await cn.OpenAsync(ct);
            await using var tx=await cn.BeginTransactionAsync(ct);
            NpgsqlCommand Command(string sql){
                var cmd=new NpgsqlCommand(sql,cn,tx);
                cmd.Parameters.AddWithValue("o",a.Org);
                cmd.Parameters.AddWithValue("f",a.Farm);
                return cmd;
            }
            await using(var setup=Command("""
                CREATE TABLE IF NOT EXISTS jornadas_v62(org text NOT NULL, finca text NOT NULL, datos jsonb NOT NULL, PRIMARY KEY(org,finca));
                INSERT INTO jornadas_v62 VALUES(@o,@f,'{}') ON CONFLICT DO NOTHING;
                """)) await setup.ExecuteNonQueryAsync(ct);
            await using var read=Command("SELECT datos::text FROM jornadas_v62 WHERE org=@o AND finca=@f FOR UPDATE");
            var state=JsonNode.Parse((string)(await read.ExecuteScalarAsync(ct))!)!.AsObject();
            foreach(var node in changes) {
                var item=node!.AsObject();
                var type=Str(item,"type");
                if (!CanWrite(a.Role,type)) return Results.StatusCode(403);
                var value=item["data"]!.AsObject();
                var id=Str(value,"id");
                if(!Guid.TryParseExact(id,"D",out _))return Results.BadRequest();
                var key=type+"/"+id;
                var previous=state[key];
                if (JsonNode.DeepEquals(value,previous?["data"])) continue;
                var rev=previous?["rev"]?.GetValue<int>()??0;
                if(rev!=item["rev"]!.GetValue<int>() || (rev>0 && (type!="declaracion" ||
                     Str(previous!["data"]!.AsObject(),"estado")=="ANULADA" ||
                     Rows(state,"recepcion").Any(r=>Str(r,"declaracion_id")==id)))) return Results.Conflict();
                if (!Complete(type,value))return Results.BadRequest();
                state[key]=new JsonObject {["rev"]=rev+1,["data"]=value.DeepClone(),["user"]=a.User};
            }
            if(changes.Count>0){
                if(!Valid(state))return Results.Conflict();
                await using var write=Command("UPDATE jornadas_v62 SET datos=CAST(@d AS jsonb) WHERE org=@o AND finca=@f");
                write.Parameters.AddWithValue("d",state.ToJsonString());
                await write.ExecuteNonQueryAsync(ct);
            }
            await using(var init=Command("CREATE TABLE IF NOT EXISTS fotos_v62(org text,finca text,clave text,revision integer NOT NULL,foto bytea NOT NULL,PRIMARY KEY(org,finca,clave))"))await init.ExecuteNonQueryAsync(ct);
            await using(var fotos=Command("SELECT clave,revision FROM fotos_v62 WHERE org=@o AND finca=@f")){
                await using var r=await fotos.ExecuteReaderAsync(ct);
                var index=new JsonObject();
                while(await r.ReadAsync(ct)){
                    var k=r.GetString(0);
                    if(k.StartsWith("recepcion:")||a.Role is "administrador" or "productor" || a.Role=="centro" && k.StartsWith("pago:"))index[k]=r.GetInt32(1);
                }
                state["_fotos"]=index;
            }
            await tx.CommitAsync(ct);
            if (a.Role is "acopiador" or "queseria") {
                foreach(var k in state.Select(p=>p.Key).Where(k=>k.StartsWith("cuenta/")||k.StartsWith("pago/")).ToList())state.Remove(k);
            }
            if(a.Role is not ("productor" or "administrador")){
                foreach(var k in state.Select(p=>p.Key).Where(k=>k.StartsWith("animal/")).ToList())state.Remove(k);
            }
            return Results.Ok(state);
        } catch (Exception ex) when(ex is InvalidOperationException or FormatException or OverflowException or NullReferenceException or ArgumentException or System.Text.Json.JsonException) {
            return Results.BadRequest();
        }
    }

    private static string Str(JsonObject row,string k)=>row[k]?.GetValue<string>()??"";
    private static decimal Num(JsonObject row,string k)=>decimal.Parse(row[k]!.ToJsonString(),System.Globalization.NumberStyles.Float,System.Globalization.CultureInfo.InvariantCulture);
    private static IEnumerable<JsonObject> Rows(JsonObject state,string type)=>state.Where(pair=>pair.Key.StartsWith(type+"/",StringComparison.Ordinal)).Select(pair=>pair.Value!["data"]!.AsObject());

    private static bool Complete(string type,JsonObject row){
        var required=type switch {
            "animal"=>"id codigo_identificacion nombre raza fecha_nacimiento_utc estado_productivo produccion_individual_litros total_partos notas",
            "ordeno"=>"id fecha_utc turno litros vacas_en_ordeno destino observaciones",
            "declaracion"=>"id comprador_nombre origen_ordeno_id fecha_hora_utc litros precio_pactado_bs estado observaciones updated_at_ms fecha_creacion fecha_actualizacion",
            "recepcion"=>"id codigo_lote_trazabilidad origen_ordeno_id fecha_hora_entrega cantidad_litros tipo_envase estado_operativo observaciones declaracion_id rechazados control_id temperatura_celsius prueba_alcohol_aprobada densidad motivo_rechazo fecha_evaluacion",
            "cuenta"=>"id entrega_id comprador_id comprador_nombre fecha_entrega_utc litros precio_pactado_bs descuentos_bs total_esperado_bs comprobante_local observaciones",
            "pago"=>"id liquidacion_id fecha_pago_utc monto_bs metodo_pago referencia_comprobante registrado_por_perfil",
            _=>""
        };
        var fields=required.Split(' ');
        if(fields.Length!=row.Count || !fields.All(row.ContainsKey))return false;
        foreach(var f in fields){
            if(row[f]==null){
                if(f=="produccion_individual_litros"||f=="origen_ordeno_id"|| f=="motivo_rechazo" || type=="declaracion" && (f=="precio_pactado_bs"||f=="comprador_nombre"))continue;
                return false;
            }
            if(f=="id"||f.EndsWith("_id",StringComparison.Ordinal)){
                if(!Guid.TryParseExact(Str(row,f),"D",out _))return false;
            }else if(f.StartsWith("fecha_") || f is "total_partos" or "updated_at_ms" or "vacas_en_ordeno" or "prueba_alcohol_aprobada"){
                _=row[f]!.GetValue<long>();
            }else if(f.EndsWith("_bs")||f is "produccion_individual_litros" or "litros" or "cantidad_litros" or "rechazados" or "temperatura_celsius" or "densidad"){
                _=Num(row,f);
            }else if(Str(row,f).Length>4096 || (f!="notas" && f!="observaciones" && f!="motivo_rechazo" && string.IsNullOrWhiteSpace(Str(row,f))))return false;
        }
        return true;
    }

    private static bool Valid(JsonObject state){
        var tags=new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        if(Rows(state,"animal").Any(an=>!tags.Add(Str(an,"codigo_identificacion").Trim())))return false;
        var orders=Rows(state,"ordeno").ToDictionary(r=>Str(r,"id"),r=>Num(r,"litros"));
        if(orders.Values.Any(n=>n<=0))return false;
        var declared=new Dictionary<string,JsonObject>();
        foreach(var d in Rows(state,"declaracion")){
            if(Str(d,"estado")=="ANULADA") continue;
            var order=Str(d,"origen_ordeno_id");
            var n=Num(d,"litros");
            if(n<=0 || Str(d,"estado")!="DECLARADA" || (order!=""&&(!orders.ContainsKey(order)||(orders[order]-=n)<0)))return false;
            declared.Add(Str(d,"id"),d);
        }
        var accepted=new Dictionary<string,decimal>();
        var lots=new HashSet<string>();
        foreach(var e in Rows(state,"recepcion")){
            var n=Num(e,"cantidad_litros");
            var reject=Num(e,"rechazados");
            if(Num(e,"densidad") is <1.015m or >1.045m || Num(e,"temperatura_celsius") is <-2m or >45m ||
               Num(e,"prueba_alcohol_aprobada") is not (1 or 0) || Str(e,"estado_operativo")=="ACEPTADA" && Num(e,"temperatura_celsius")>10)return false;
            if(!declared.Remove(Str(e,"declaracion_id"),out var d)||Num(d,"litros")!=n ||
               Str(d,"origen_ordeno_id")!=Str(e,"origen_ordeno_id")||reject<0||reject>n||
               !lots.Add(Str(e,"codigo_lote_trazabilidad")) || (reject>0&&Str(e,"motivo_rechazo").Trim().Length==0))return false;
            if(Str(e,"estado_operativo")=="ACEPTADA" && reject<n && Num(e,"prueba_alcohol_aprobada")==1)
                accepted.Add(Str(e,"id"),n-reject);
            else if(Str(e,"estado_operativo")!="RECHAZADA"||reject!=n)return false;
        }
        var balance=new Dictionary<string,decimal>();
        foreach(var l in Rows(state,"cuenta")){
            if(!accepted.Remove(Str(l,"entrega_id"),out var n)||n!=Num(l,"litros")||Num(l,"precio_pactado_bs")<=0||Num(l,"descuentos_bs")<0)return false;
            var total=Math.Round(n*Num(l,"precio_pactado_bs")-Num(l,"descuentos_bs"),2,MidpointRounding.AwayFromZero);
            if(total<=0||total!=Num(l,"total_esperado_bs"))return false;
            balance.Add(Str(l,"id"),total);
        }
        var refs=new HashSet<(string,string)>();
        foreach(var p in Rows(state,"pago")){
            var l=Str(p,"liquidacion_id");
            var reference=Str(p,"referencia_comprobante").Trim().ToUpperInvariant();
            var amount=Num(p,"monto_bs");
            if(reference==""||!refs.Add((l,reference))||amount<=0||amount!=Math.Round(amount,2)||!balance.ContainsKey(l)||(balance[l]-=amount)<0)return false;
        }
        return true;
    }
}