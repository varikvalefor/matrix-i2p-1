#!/bin/ksh

echo "ni'o la .varik. cu jinvi le du'u la'oi .Synapse. co'e ja jai sarcu tu'a le cmalu proga  .i xu la'oi .Synapse. pagbu lo skami ciste\n\nVARIK opines that Synapse is necessary (for the script) or whatever.  Synapse is installed?\n";
read synapseI?"synapse (Y/N): ";
[ "$synapseI" != Y ] || exit;

echo "ni'o ma mulno ke .internet. cmene lo kibyse'u  .i la .varik. kanpe lo nu zo'oi .i2p. ro moi lo'i pagbu\n.i la .varik. cu jinvi le du'u co'e ja sarcu fa lo su'u lidne lo nu dafsku kei fa lo nu zbasu lo me'oi .I2P. co'e\n\nWhat is the FQDN of the server?  VARIK expects that \"i2p\" is the final part.\n\nVARIK opines that that (creating an I2P service precedes answering) is necessary/whatever.\n";
read KIBYSEHU?"homeserver FQDN: ";

echo "ni'o ma mu'oi zoi. public_baseurl .zoi.  .i la .varik. cu kanpe tu'a zoi zoi. https://$KIBYSEHU/ .zoi.\n\nWhat is the public_baseurl?  VARIK expects \"https://$KIBYSEHU/\".\n";
read BASEURL?"base URL: ";

echo "ni'o la .varik. cu jinvi le du'u lo me'oi .proxy. cu co'e ja jai sarcu tu'a la'oi .I2P.  .i ma judri lo me'oi .I2P. me'oi .proxy.  .i mupli fa zoi zoi. http://127.0.0.1:4444 .zoi.\n\nVARIK opines that a proxy is necessary/whatever for I2P stuff.  What is the address of the I2P proxy?  \"http://127.0.0.1:4444\" is an example.\n"
read HTTP_PROXY?"HTTP proxy address: ";
read REPORT_STATS?"report_stats (True/False): ";

echo "ni'o ma me'oi .proxy. judri lo me'oi .Matrix. kibyse'u  .i la .varik. cu kanpe lo nu du la'e zoi zoi. 127.0.0.1 .zoi. va'o lo nu lo me'oi .proxy. kibyse'u cu me'oi .Matrix. kibyse'u\n\nWhat is the address (with regard to the proxy server) of the Matrix server?  VARIK expects that the address is (in the event of that the proxy server is the Matrix server) \"127.0.0.1\".\n"
read MXKIBYSEHU_IP?"IP address of Matrix server: ";

case "$(uname -s)" in
	"Linux")
		# .i la .varik. cu morji le du'u le me'oi .Debian. kibyse'u je ke jai se zukte be vo'a cu co'e ja zmiku tu'a le datnyvei cmene
		#
		# VARIK remembers that the Debian server which is used by VARIK automatically/whateverly creates the file paths.
		BASEDIR="/var/run/matrix-synapse"
		PID_DATNYVEI="/var/run/matrix-synapse.pid";
		LOGCFG_DATNYVEI="/etc/matrix-synapse/log.yaml";
		DB_DATNYVEI="/var/lib/matrix-synapse/homeserver.db";
		MSP_DATNYVEI="/var/lib/matrix-synapse/media";
		SKP_DATNYVEI="/etc/matrix-synapse/$KIBYSEHU.signing.key";
		CERT_PAMOI="/etc/matrix-synapse/kibysehu";
		CFG_DATNYVEI="/var/run/matrix-synapse.pid";

		NGINX="N";;
	"OpenBSD")
		# .i la .varik. cu morji le du'u le me'oi .OpenBSD. kibyse'u je ke jai se zukte be vo'a cu co'e ja zmiku tu'a le datnyvei cmene
		#
		# VARIK remembers that the OpenBSD server which is used by VARIK automatically/whateverly creates the file paths.
		PID_DATNYVEI="/var/synapse/homeserver.pid";
		DB_DATNYVEI="/var/synapse/homeserver.db";
		LOGCFG_DATNYVEI="/var/synapse/logging.yaml";
		MSP_DATNYVEI="/var/synapse/media_store";
		SKP_DATNYVEI="/var/synapse/$KIBYSEHU.signing.key";
		CERT_PAMOI="/var/synapse/kibysehu";
		CFG_DATNYVEI="/var/synapse/homeserver.yaml";

		echo "ni'o la .varik. cu jinvi le du'u lo su'o versiio be lo jai sarcu be lo nu la'oi .Synapse. jai rinka lo me'oi .TLS. co'e be lo se kibyse'u cu co'e ja tolmapti tu'a la'oi .OpenBSD.  .i xu djica lo nu la'oi .NGINX. jai rinka tu'a la'oi .TLS.\n\nVARIK opines that some version of a thing which is necessary for that (Synapse does TLS stuff for clients) is incompatible with OpenBSD.  That (NGINX does TLS stuff) is desired?\n";
		read NGINX?"nginx (Y/N): ";;
esac;

# | .i la .varik. cu jinvi le du'u srana fa la'oi .rqXTOf2c. noi ke'a pinka le velcki be fi la'oi .Synapse.
# .i sa'u la .varik. na jinvi le du'u lo me'oi .certificate. jatna cu jai sarcu tu'a la'oi .I2P.
#
# VARIK opines that rqXTOf2c, which is a comment regarding the explanation for Synapse, is relevant.
# SIMPLIFICATION.  VARIK does not opine that certificate authorities are necessary for I2P stuff.
openssl req\
	-newkey rsa:8192\
	-x509\
	-sha256\
	-days 3650\
	-nodes\
	-keyout $CERT_PAMOI.key\
	-out $CERT_PAMOI.crt \
	-subj "/CN=$KIBYSEHU";

function cnino
{
	echo "$1: $2" >> $CFG_DATNYVEI;
}

function cninoM
{
	echo "$1" >> $CFG_DATNYVEI;
}

# | .i rinka lo nu kunti fa lo datnyvei
#
# The thing "empties" the file.
echo -n > $CFG_DATNYVEI;

cnino pid_file "\"$PID_DATNYVEI\"";
cnino server_name "\"$KIBYSEHU\"";
cnino public_baseurl "\"$BASEURL\"";

cat <<EOF >> $CFG_DATNYVEI
listeners:
  - bind_addresses:
    - ::1
    - 127.0.0.1
EOF

if [ "$NGINX" != "Y" ]
then
	YAML_PORT="8448";
	YAML_TLS="true";
else
	YAML_PORT="8008";
	YAML_TLS="false";
fi

cninoM "    port: $YAML_PORT";
cninoM "    tls: $YAML_TLS";

cat <<EOF >> $CFG_DATNYVEI
    resources:
    - compress: false
      names:
      - client
      - federation
      - keys
    type: http
    x_forwarded: true
federation:
  client_timeout: 180s
  client_timeout_ms: 180000
  max_short_retry_delay: 7s
  max_long_retry_delay: 100s
  max_short_retries: 5
  max_long_retries: 20
  destination_min_retry_interval: 30s
  destination_retry_multiplier: 5
  destination_max_retry_interval: 1h
database:
  name: sqlite3
  args:
EOF

cnino "    database" "$DB_DATNYVEI"
cnino log_config "$LOGCFG_DATNYVEI"
cnino media_store_path "$MSP_DATNYVEI"
cnino signing_key_path "$SKP_DATNYVEI"

cat <<EOF >> $CFG_DATNYVEI
trusted_key_servers:
  # | .i la .varik. cu birti lo du'u xu kau sarcu kei naje cu morji le
  # du'u le cipra kibyse'u cu tavla pe'a lo kibyse'u ba lo nu vo'a jmina
  # pe'a le srana be la'o zoi. MATRIX.VARIKVALEFOR.I2P. .zoi.
  # .i la .varik. na birti lo du'u xu kau ronsa zo'e pe
  # zoi zoi. accept_keys_insecurely .zoi
  # .i la .varik. cu zukyjdipei tu'a lo cipra
  #
  # VARIK is not certain about whether the thing is necessary.  But
  # VARIK remembers that that (VARIK "adds" the thing regarding
  # MATRIX.VARIKVALEFOR.I2P.) precedes that the server federates.
  # VARIK is not certain about whether the thing is redundant with
  # the "accept_keys_insecurely" stuff.
  # VARIK considers testing.
  - server_name: matrix.varikvalefor.i2p
    accept_keys_insecurely: true

# rqXTOf2c.
#
# ni'o la .varik. na jinvi le du'u zasti fa lo mapti je ke
# me'oi .certificate. jatna pe la'oi .I2P.  .i ji'a la .varik. na jinvi
# le du'u la'oi .TLS. mutce le ka ce'u na'e ronsa kei va'o tu'a la'oi
# .I2P.
# .i ku'i la .varik. cu jinvi le du'u la'oi .TLS. co'e ja jai sarcu tu'a
# la'oi .Matrix. va'o le velcki
# .i la .varik. na jinvi le du'u xrani fa lo nu curmi lo me'oi .I2P.
# me'oi .certificate.
#
# VARIK does not opine that an appropriate (certificate authority) for
# I2P exists.  Additionally, VARIK does not opine that TLS is extremely
# non-redundant with regard to I2P.
# But VARIK opines that TLS is necessary/whatever for compliance with
# the specification of Matrix.
# VARIK does not opine that permitting I2P certificates is harmful.
federation_verify_certificates: false
federation_certificate_verification_whitelist:
  - "*.i2p"

EOF

cnino tls_private_key_path "\"$CERT_PAMOI.key\"";
cnino tls_certificate_path "\"$CERT_PAMOI.crt\"";

cat <<EOF >> $CFG_DATNYVEI
# ni'o la .varik. cu jijyji'i jenai birti le du'u mapti tu'a lo ro
# kibyse'u  .i zo'e joi lo samselpla be la'oi .Synapse. na mutce le ka
# ce'u slabu la .varik.
# .i la .varik. cu jinvi le du'u filri'a lo nu tavla pe'a lo cnino
# kibyse'u
#
# VARIK suspects that the thing applies to all servers.  But VARIK is
# not certain.  The source code (of Synapse) and whatnot are not very
# familiar to VARIK.
# VARIK opines that the thing faciliates federating with new servers.
accept_keys_insecurely: true
serve_server_wellknown: true

EOF

cnino http_proxy "$HTTP_PROXY";
cnino https_proxy "$HTTP_PROXY";
cnino report_stats "$REPORT_STATS";

if [ "$NGINX" = "Y" ]
then
	echo ".i la .varik. cu jinvi le du'u mapti fa lo nu jmina pe'a fi la'o zoi. nginx.conf .zoi.\n\nVARIK opines that \"adding\" (to nginx.conf) the stuff is appropriate.\n";
	sed -e "s!CMENE!$KIBYSEHU!g" < etc/nginx-etc;
fi

echo "\n\n.i ji'a la .varik. cu jinvi le du'u mapti fa lo nu jmina pe'a fi le me'oi .I2Pd. velcki\n\nAdditionally, VARIK opines that adding (to the I2Pd configuration) is appropriate.\n";
echo "[MAYTRICKS]\ntype=server\nhost=$MXKIBYSEHU_IP\ninport=443\nport=8448\nkeys=maytricks.dat";
echo;
echo "[MAYTRICKS2]\ntype=server\nhost=$MXKIBYSEHU_IP\ninport=8448\nport=8448\nkeys=maytricks.dat";
