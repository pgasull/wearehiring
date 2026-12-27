require "rails_helper"

RSpec.describe RedisTLS do
  describe ".ssl_params" do
    it "enables peer certificate verification by default" do
      params = described_class.ssl_params({})

      expect(params[:verify_mode]).to eq(OpenSSL::SSL::VERIFY_PEER)
      expect(params).not_to have_key(:ca_file)
    end

    it "uses the configured CA certificate when provided" do
      params = described_class.ssl_params("REDIS_CA_FILE" => "/etc/ssl/redis/ca.pem")

      expect(params[:verify_mode]).to eq(OpenSSL::SSL::VERIFY_PEER)
      expect(params[:ca_file]).to eq("/etc/ssl/redis/ca.pem")
    end

    it "does not configure an empty CA certificate path" do
      params = described_class.ssl_params("REDIS_CA_FILE" => "")

      expect(params).not_to have_key(:ca_file)
    end

    it "builds an OpenSSL context with hostname verification enabled" do
      context = OpenSSL::SSL::SSLContext.new
      context.set_params(described_class.ssl_params({}))

      expect(context.verify_mode).to eq(OpenSSL::SSL::VERIFY_PEER)
      expect(context.verify_hostname).to be(true)
    end
  end
end
