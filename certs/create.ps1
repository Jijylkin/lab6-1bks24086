$ErrorActionPreference = 'Stop'
$keytool = (Get-Command keytool -ErrorAction Stop).Source
$student = '1БКС24086'
$password = 'lab6pass'
Set-Location $PSScriptRoot

function kt {
    & $keytool @args
    if ($LASTEXITCODE -ne 0) { throw 'Ошибка keytool' }
}

if ((Test-Path 'samples-1bks24086-ca.p12') -or (Test-Path 'samples-1bks24086.p12')) {
    throw 'Хранилища уже существуют. Для повторного создания используйте отдельную папку.'
}

kt -exportcert -rfc -keystore course-issuing-ca.p12 -storepass courseCAPass -alias courseca -file course-issuing-ca.crt

kt -genkeypair -alias samples-ca -keyalg RSA -keysize 3072 -sigalg SHA384withRSA -validity 30 -dname "CN=Samples $student CA,OU=$student,O=RBPO,C=RU" -ext 'BC:critical=ca:true,pathlen:0' -ext 'KU:critical=keyCertSign,cRLSign' -storetype PKCS12 -keystore samples-1bks24086-ca.p12 -storepass $password -keypass $password
kt -certreq -alias samples-ca -keystore samples-1bks24086-ca.p12 -storepass $password -file samples-1bks24086-ca.csr
kt -gencert -rfc -alias courseca -keystore course-issuing-ca.p12 -storepass courseCAPass -infile samples-1bks24086-ca.csr -outfile samples-1bks24086-ca.crt -validity 30 -sigalg SHA384withRSA -ext 'BC:critical=ca:true,pathlen:0' -ext 'KU:critical=keyCertSign,cRLSign'
kt -importcert -noprompt -alias course-root -file course-root-ca.crt -keystore samples-1bks24086-ca.p12 -storepass $password
kt -importcert -noprompt -alias course-issuing -file course-issuing-ca.crt -keystore samples-1bks24086-ca.p12 -storepass $password
kt -importcert -noprompt -alias samples-ca -file samples-1bks24086-ca.crt -keystore samples-1bks24086-ca.p12 -storepass $password

kt -genkeypair -alias samples-https -keyalg RSA -keysize 3072 -sigalg SHA384withRSA -validity 29 -dname "CN=Samples $student TLS,OU=$student,O=RBPO,C=RU" -storetype PKCS12 -keystore samples-1bks24086.p12 -storepass $password -keypass $password
kt -certreq -alias samples-https -keystore samples-1bks24086.p12 -storepass $password -file samples-1bks24086.csr
kt -gencert -rfc -alias samples-ca -keystore samples-1bks24086-ca.p12 -storepass $password -infile samples-1bks24086.csr -outfile samples-1bks24086.crt -validity 29 -sigalg SHA384withRSA -ext 'BC:critical=ca:false' -ext 'KU:critical=digitalSignature,keyEncipherment' -ext EKU=serverAuth -ext 'SAN=dns:localhost,ip:127.0.0.1'
kt -importcert -noprompt -alias course-root -file course-root-ca.crt -keystore samples-1bks24086.p12 -storepass $password
kt -importcert -noprompt -alias course-issuing -file course-issuing-ca.crt -keystore samples-1bks24086.p12 -storepass $password
kt -importcert -noprompt -alias samples-ca -file samples-1bks24086-ca.crt -keystore samples-1bks24086.p12 -storepass $password
kt -importcert -noprompt -alias samples-https -file samples-1bks24086.crt -keystore samples-1bks24086.p12 -storepass $password


kt -exportcert -rfc -alias samples-ca -keystore samples-1bks24086-ca.p12 -storepass $password -file samples-1bks24086-ca.crt
kt -exportcert -rfc -alias samples-https -keystore samples-1bks24086.p12 -storepass $password -file samples-1bks24086.crt

