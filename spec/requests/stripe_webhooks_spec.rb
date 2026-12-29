require "rails_helper"

RSpec.describe "Stripe webhooks", type: :request do
  describe "POST /stripe/webhook" do
    let(:event) { double(id: "evt_test_123", type: "checkout.session.completed") }

    it "rejects a request with an invalid signature" do
      allow(Stripe::Webhook).to receive(:construct_event)
        .and_raise(Stripe::SignatureVerificationError.new("invalid signature", "sig"))

      post "/stripe/webhook", params: "{}", headers: { "Stripe-Signature" => "invalid" }

      expect(response).to have_http_status(:bad_request)
    end

    it "processes a validly signed event" do
      processor = instance_double(StripeWebhookProcessor, call: true)
      allow(Stripe::Webhook).to receive(:construct_event).and_return(event)
      allow(StripeWebhookProcessor).to receive(:new).and_return(processor)

      post "/stripe/webhook", params: "{}", headers: { "Stripe-Signature" => "valid" }

      expect(response).to have_http_status(:ok)
      expect(processor).to have_received(:call).with(event)
    end
  end
end
