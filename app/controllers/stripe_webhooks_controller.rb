# frozen_string_literal: true

class StripeWebhooksController < ActionController::API
  def create
    event = Stripe::Webhook.construct_event(
      request.raw_post,
      request.headers["Stripe-Signature"],
      ENV.fetch("STRIPE_WEBHOOK_SECRET")
    )

    StripeWebhookProcessor.new.call(event)

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  rescue KeyError => e
    Rails.logger.error("Stripe webhook configuration error: #{e.message}")
    head :internal_server_error
  end
end
