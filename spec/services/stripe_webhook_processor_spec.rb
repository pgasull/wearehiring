require "rails_helper"

RSpec.describe StripeWebhookProcessor do
  describe "#call" do
    let(:job) do
      FactoryBot.create(
        :job, :full_time, :junior, :product,
        stripe_checkout_session_id: "cs_test_123",
        open: false
      )
    end
    let(:session) do
      double(
        id: "cs_test_123",
        mode: "payment",
        payment_status: "paid",
        metadata: { "job_id" => job.id.to_s }
      )
    end
    let(:event) do
      double(
        id: "evt_test_123",
        type: "checkout.session.completed",
        data: double(object: session)
      )
    end

    it "opens the job only after a paid session matching the stored checkout session" do
      expect { described_class.new.call(event) }
        .to change { job.reload.open }.from(false).to(true)

      expect(job.reload.paid_at).to be_present
    end

    it "does not open a job when the checkout session does not match" do
      allow(session).to receive(:id).and_return("cs_another_session")

      expect { described_class.new.call(event) }
        .not_to change { job.reload.open }

      expect(job.reload.paid_at).to be_nil
    end

    it "does not open a job when Stripe reports an unpaid session" do
      allow(session).to receive(:payment_status).and_return("unpaid")

      expect { described_class.new.call(event) }
        .not_to change { job.reload.open }

      expect(job.reload.paid_at).to be_nil
    end

    it "does not process the same Stripe event twice" do
      described_class.new.call(event)

      expect { described_class.new.call(event) }
        .not_to change { StripeWebhookEvent.count }
    end

    it "ignores unrelated event types" do
      allow(event).to receive(:type).and_return("payment_intent.created")

      expect { described_class.new.call(event) }
        .not_to change { StripeWebhookEvent.count }
    end
  end
end
