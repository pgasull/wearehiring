require "rails_helper"

RSpec.describe "Stripe webhooks", type: :request do
  describe "POST /stripe/webhook" do
    it "rejects a request with an invalid signature" do
      allow(Stripe::Webhook).to receive(:construct_event)
        .and_raise(Stripe::SignatureVerificationError.new("invalid signature", "sig"))

      post "/stripe/webhook", params: "{}", headers: { "Stripe-Signature" => "invalid" }

      expect(response).to have_http_status(:bad_request)
    end
  end
end
