require "rails_helper"

RSpec.describe StripeWebhookEvent, type: :model do
  it "requires a Stripe event ID" do
    expect(described_class.new).not_to be_valid
    expect(described_class.new.errors.of_kind?(:stripe_event_id, :blank)).to be(true)
  end

  it "accepts a Stripe event ID" do
    event = described_class.new(stripe_event_id: "evt_123")

    expect(event).to be_valid
  end
end
