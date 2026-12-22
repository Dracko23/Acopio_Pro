"""Verifica APK locales. Solo admite un certificado público en formato DER."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

APP = Path(__file__).resolve().parents[1]
SALIDA = APP / 'build/app/outputs'
APK = SALIDA / 'flutter-apk'
ID = 'bo.upds.agroacopio.agroacopio_tarija'


def exigir(ok, mensaje):
    if not ok:
        raise SystemExit(mensaje)


def huella(ruta):
    with ruta.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def ejecutar(*args):
    p = subprocess.run(args, capture_output=True, env={**os.environ, 'LC_ALL':'C'})
    exigir(p.returncode == 0, f'No pasó la verificación con {Path(args[0]).name}. Revisa el archivo en privado.')
    return p.stdout.decode(errors='replace')


def herramientas():
    sdk = Path(os.environ.get('ANDROID_HOME') or os.environ.get('ANDROID_SDK_ROOT')
               or Path.home()/'Android/Sdk')
    carpetas = [p for p in (sdk/'build-tools').glob('*') if (p/'apksigner').is_file()
                and (p/'aapt').is_file() and re.fullmatch(r'\d+(\.\d+)*',p.name)]
    exigir(carpetas, 'Revisa ANDROID_HOME y Android Build Tools.')
    return max(carpetas, key=lambda p:tuple(map(int,p.name.split('.'))))


def verificar(tipo):
    ruta = APK / f'app-{tipo}.apk'
    exigir(ruta.is_file(), f'Falta {ruta.name}.')
    tools = herramientas()
    manifest = ejecutar(tools/'aapt','dump','badging',ruta)
    exigir(all(s in manifest for s in [f"package: name='{ID}'",
            "versionName='1.0.0'", "application-label:'LactoRuta Tarija'",'ic_lactoruta'])
            and re.search(r"versionCode='[1-9]\d*'", manifest) is not None,
            'Comprueba identidad, etiqueta, versión e icono del APK.')
    nativas = next((s for s in manifest.splitlines() if s.startswith('native-code:')), '')
    exigir(all(abi in nativas for abi in ('armeabi-v7a','arm64-v8a','x86_64')), 'Se requiere el APK universal.')
    firmas = ejecutar(tools/'apksigner','verify','--verbose','--print-certs',ruta)
    certs = re.findall(r'^Signer #\d+ certificate SHA-256 digest: (\w+)',firmas,re.M)
    exigir(len(certs)==1, 'Comprueba los certificados del APK.')
    if tipo=='release':
        exigir('android debug' not in firmas.lower() and 'application-debuggable' not in manifest,
                'Se rechazó la firma de prueba o la variante depurable.')
    tam = ruta.stat().st_size
    vc = re.search(r"versionCode='(\d+)'", manifest)
    ver_label = f"1.0.0+{vc.group(1)}" if vc else '1.0.0'
    datos = dict(bytes=tam, MB=round(tam/1000000,3), version=ver_label, sha256=huella(ruta), certificado=certs[0].lower())
    print(f'{ruta.name}   {tam} bytes   {datos["MB"]:.3f} MB')
    print('SHA-256 del archivo',datos['sha256'])
    print('SHA-256 del certificado',datos['certificado'])
    print('\n'.join(s for s in firmas.splitlines() if s.startswith('Verified using') and s.endswith('true')))
    return datos


def comprobar_certificado(der):
    exigir(der and der.suffix.lower()=='.der' and der.is_file(),'Usa --certificado con el certificado público .der del equipo.')
    fechas=ejecutar('openssl','x509','-inform','DER','-in',der,'-noout','-dates')
    comienzo,fin=[datetime.datetime.strptime(l.split('=',1)[1],'%b %d %H:%M:%S %Y GMT')
                  for l in fechas.splitlines()[:2]]
    minimo=comienzo.replace(year=comienzo.year+25, day=28 if comienzo.month==2 and comienzo.day==29 else comienzo.day)
    exigir(fin>=minimo and comienzo<=datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)<fin,
            'Comprueba la fecha y la vigencia mínima del certificado del equipo.')
    print('Validez del certificado',comienzo.date(),'a',fin.date())
    return huella(der)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--censurado',action='store_true')
    ap.add_argument('--debug',action='store_true')
    ap.add_argument('--certificado',type=Path)
    ap.add_argument('--entrega',type=Path)
    flags=ap.parse_args()
    if flags.censurado:
        props=APP/'android/key.properties'
        exigir(props.is_file(),'Falta android/key.properties. La plantilla no acredita una firma.')
        claves={s.split('=',1)[0].strip() for s in props.read_text().splitlines() if '=' in s and s.split('=',1)[1].strip()}
        print('android/key.properties · vista protegida')
        for k in ('storePassword','keyPassword','keyAlias','storeFile'):
            print(k+'='+('[OCULTO]' if k in claves else '[FALTA]'))
        return
    debug=verificar('debug')
    print(ID,'· LactoRuta Tarija ·',debug.get('version','1.0.0'),'· ic_lactoruta')
    if flags.debug:
        return
    esperado=comprobar_certificado(flags.certificado)
    release=verificar('release')
    exigir(release['certificado']==esperado!=debug['certificado'],'La firma no coincide con el certificado Release previsto.')
    mapa=SALIDA/'mapping/release/mapping.txt'
    exigir(mapa.exists() and mapa.stat().st_size>0, 'Falta mapping.txt. Revisa la ejecución de R8.')
    ahorro=round(100*(1-release['bytes']/debug['bytes']),2)
    print(f'Coincide el certificado Release · R8 con mapping.txt · reducción {ahorro:.2f} %')
    if flags.entrega:
        carpeta=flags.entrega.resolve()
        exigir(not carpeta.is_relative_to(APP.parent),'Usa una carpeta de entrega fuera del repositorio.')
        carpeta.mkdir(mode=0o700,parents=True,exist_ok=True)
        destino=carpeta/'app-release.apk'
        resumen=carpeta/'mediciones.json'
        exigir(not destino.exists() and not resumen.exists(),'Conserva la entrega previa y usa otra carpeta.')
        with (APK/destino.name).open('rb') as src,destino.open('xb') as dst:
            shutil.copyfileobj(src,dst)
        exigir(huella(destino)==release['sha256'],'Revisa la copia antes de instalar.')
        with resumen.open('x') as f:
            json.dump(dict(app=ID,version='1.0.0+1',debug=debug,release=release,reduccion=ahorro,
                       mapping_sha256=huella(mapa)),f,indent=2)
        print('Copia verificada. Conserva mapping.txt en privado.')


if __name__=='__main__':
    main()
