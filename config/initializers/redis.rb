require "openssl"

module RedisTLS
  # Redis clients use the system trust store by default. Set REDIS_CA_FILE
  # when the Redis provider supplies a private CA certificate.
  def self.ssl_params(env = ENV)
    params = { verify_mode: OpenSSL::SSL::VERIFY_PEER }
    ca_file = env["REDIS_CA_FILE"]
    params[:ca_file] = ca_file if ca_file && !ca_file.empty?
    params
  end
end

REDIS_SSL_PARAMS = RedisTLS.ssl_params.freeze

uri = ENV["REDIS_TLS_URL"] || "redis://localhost:6379/"
REDIS = Redis.new(url: uri, ssl_params: REDIS_SSL_PARAMS)
