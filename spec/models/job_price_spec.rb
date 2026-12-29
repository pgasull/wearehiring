require "rails_helper"

RSpec.describe JobPrice, type: :model do
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }

  it "exposes jobs associated with the price" do
    price = create(:job_price)
    job = create(:job, job_price: price)

    expect(price.jobs).to include(job)
  end
end
