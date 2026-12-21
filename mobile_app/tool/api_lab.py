"""Inicia API local con tokens efímeros de prueba y socket de un clúster aislado."""
from pathlib import Path
import secrets, os, sys, hashlib, subprocess, tempfile
root=Path(sys.argv[1]).resolve()
assert root.name.startswith('lacto62-') and (root/'pg/PG_VERSION').exists()
env=dict(os.environ,ASPNETCORE_URLS='http://127.0.0.1:5167',ConnectionStrings__PostgreSql=f'Host={root};Database=postgres;Username={os.getlogin() if os.isatty(0) else os.environ["USER"]}',DatabaseProvider='PostgreSql',ASPNETCORE_ENVIRONMENT="Production")
api=Path('../backend_net/LactoRuta.SyncApi/bin/Release/net9.0/LactoRuta.SyncApi.dll').resolve()
farm=secrets.token_hex(6)
for i,role in enumerate(['productor','centro','acopiador','productor','administrador']):
    token=secrets.token_hex(32)
    env[f'LAB_{i}']=token
    for key,value in dict(User=f'user{i}',Org='sur' if i!=3 else 'norte',Farm=farm,Role=role,Sha256=hashlib.sha256(token.encode()).hexdigest()).items():
        env[f'Accounts__{i}__{key}']=value
with subprocess.Popen(['dotnet',str(api)],cwd=api.parent,env=env) as server:
    try:
        import time,urllib.request
        for _ in range(40):
            try:
                urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:5167/api/v62/sesion',headers={'Authorization':'Bearer '+env['LAB_0']}),timeout=2)
                break
            except OSError:time.sleep(0.4)
        else:raise RuntimeError('API no disponible')
        sys.exit(subprocess.call(['flutter','test','--no-pub','-r','expanded','tool/jornada_api_test.dart'],env=env))
    finally:server.terminate()
