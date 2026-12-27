# frozen_string_literal: true

class AddStripeCheckoutTracking < ActiveRecord::Migration[7.0]
  def change
    add_column :jobs, :stripe_checkout_session_id, :string
    add_column :jobs, :paid_at, :datetime

    create_table :stripe_webhook_events do |t|
      t.string :stripe_event_id, null: false
      t.string :event_type, null: false

      t.timestamps
    end

    add_index :stripe_webhook_events, :stripe_event_id, unique: true
  end
end
