require "openssl"

# Redis clients use the system trust store by default. Set REDIS_CA_FILE when
# the Redis provider supplies a private CA certificate.
REDIS_SSL_PARAMS = {
  verify_mode: OpenSSL::SSL::VERIFY_PEER
}.tap do |params|
  ca_file = ENV["REDIS_CA_FILE"]
  params[:ca_file] = ca_file if ca_file && !ca_file.empty?
end.freeze

uri = ENV["REDIS_TLS_URL"] || "redis://localhost:6379/"
REDIS = Redis.new(url: uri, ssl_params: REDIS_SSL_PARAMS)
