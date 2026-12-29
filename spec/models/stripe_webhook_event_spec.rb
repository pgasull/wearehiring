require "rails_helper"

RSpec.describe StripeWebhookEvent, type: :model do
  it "requires a Stripe event ID" do
    event = described_class.new

    expect(event).not_to be_valid
    expect(event.errors[:stripe_event_id]).not_to be_empty
  end

  it "accepts a Stripe event ID" do
    event = described_class.new(stripe_event_id: "evt_123")

    expect(event).to be_valid
  end
end
