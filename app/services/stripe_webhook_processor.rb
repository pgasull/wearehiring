# frozen_string_literal: true

class StripeWebhookProcessor
  PAYMENT_EVENTS = %w[
    checkout.session.completed
    checkout.session.async_payment_succeeded
  ].freeze

  def call(event)
    return unless PAYMENT_EVENTS.include?(event.type)

    session = event.data.object

    StripeWebhookEvent.transaction do
      StripeWebhookEvent.create!(
        stripe_event_id: event.id,
        event_type: event.type
      )

      job_id = session.metadata&.[]("job_id")
      job = Job.lock.find_by(id: job_id)
      next unless job
      next unless job.stripe_checkout_session_id == session.id
      next unless session.mode == "payment"
      next unless session.payment_status == "paid"

      job.update!(paid_at: job.paid_at || Time.current, open: true)
    end
  rescue ActiveRecord::RecordNotUnique
    # Stripe retries deliveries; the unique event ID makes processing idempotent.
    nil
  end
end
