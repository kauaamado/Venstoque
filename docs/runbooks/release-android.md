# Release Android do Venstoque

O ID do app é `br.com.venstoque`. O Android só aceita atualizar um app
instalado se o novo APK tiver **o mesmo ID e a mesma assinatura**. Se a
keystore se perder, a única saída é desinstalar o app — o que apaga os dados
locais e as vendas ainda não sincronizadas do celular.

## 1. Criar a keystore (uma vez só)

```bash
mkdir -p ~/venstoque-backups && chmod 700 ~/venstoque-backups
keytool -genkeypair -v \
  -keystore ~/venstoque-backups/venstoque-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias venstoque
```

O `keytool` pede uma senha e alguns dados (nome, cidade). Guarde a senha num
gerenciador de senhas.

**Backup obrigatório:** copie `venstoque-release.jks` para dois lugares
diferentes (por exemplo, um pendrive e um armazenamento em nuvem privado).

## 2. Apontar o build para a keystore

Crie `android/key.properties` (já ignorado pelo Git) com valores reais:

```properties
storeFile=/home/SEU_USUARIO/venstoque-backups/venstoque-release.jks
storePassword=SENHA_DA_KEYSTORE
keyAlias=venstoque
keyPassword=SENHA_DA_KEYSTORE
```

Sem esse arquivo, o build de **release falha** de propósito, para evitar um APK
de produção assinado com a chave de debug. Builds de debug (`flutter run`)
continuam funcionando normalmente. Para um release de teste com a chave de
debug, rode com opt-in explícito:

```bash
VENSTOQUE_DEBUG_SIGNING=1 fvm flutter build apk --release
```

Nunca instale um APK gerado assim no celular de produção. Se o arquivo existir
mas faltar algum dos 4 campos, o build também falha e diz qual campo falta.

## 3. Gerar e conferir o APK

```bash
fvm flutter build apk --release
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

O certificado exibido deve ter o nome informado no passo 1, não `Android Debug`.

## 4. Antes de cada nova versão

- Suba `version:` no `pubspec.yaml` (`1.1.0+2` → `1.1.1+3`): o número depois
  do `+` precisa sempre aumentar.
- Confira se o `.env` aponta para o projeto certo (Venstoque App em produção).
