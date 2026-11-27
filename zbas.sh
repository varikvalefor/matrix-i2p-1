case "$(uname -s)" in
	"Linux")
		CFG_DATNYVEI="/var/run/matrix-synapse.pid";;
	"OpenBSD")
		CFG_DATNYVEI="/var/synapse/homeserver.yaml";;
esac;

cat <<EOF > $CFG_DATNYVEI

pid_file: "/var/run/matrix-synapse.pid"
listeners:
  - bind_addresses:
    - ::1
    - 127.0.0.1
    port: 8443
    resources:
    - compress: false
      names:
      - client
      - federation
      - keys
    tls: true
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
    database: /var/lib/matrix-synapse/homeserver.db
log_config: "/etc/matrix-synapse/log.yaml"
media_store_path: /var/lib/matrix-synapse/media
signing_key_path: "/etc/matrix-synapse/homeserver.signing.key"
trusted_key_servers:
  - server_name: matrix.varikvalefor.i2p
    accept_keys_insecurely: true
federation_verify_certificates: false
federation_certificate_verification_whitelist:
  - "*.i2p"
tls_private_key_path: "/etc/matrix-synapse/liteserv.key"
tls_certificate_path: "/etc/matrix-synapse/liteserv.crt"
accept_keys_insecurely: true
http_proxy: http://127.0.0.1:4444
https_proxy: http://127.0.0.1:4444
serve_server_wellknown: true

EOF
