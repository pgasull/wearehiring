require "rails_helper"

RSpec.describe Job, type: :model do
  describe "associations" do
    it { expect(described_class.reflect_on_association(:user).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:category).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:job_type).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:level).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:partner).options[:optional]).to be(true) }
    it { expect(described_class.reflect_on_association(:job_price).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:inscriptions).options[:dependent]).to eq(:destroy) }
  end

  describe "validations" do
    it "requires a unique reference" do
      create(:job, reference: "unique-reference")
      duplicate = build(:job, reference: "unique-reference")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors.of_kind?(:reference, :taken)).to be(true)
    end
  end

  describe "scopes" do
    let!(:active_job) { create(:job, open: true) }
    let!(:inactive_job) { create(:job, open: false) }

    it "returns open jobs from active" do
      expect(described_class.active).to include(active_job)
      expect(described_class.active).not_to include(inactive_job)
    end

    it "returns closed jobs from inactive" do
      expect(described_class.inactive).to include(inactive_job)
      expect(described_class.inactive).not_to include(active_job)
    end
  end

  describe "#is_expired?" do
    it "returns false when no expiry date is set" do
      expect(build(:job, expiry_date: nil).is_expired?).to be(false)
    end

    it "returns true when the expiry date is in the past" do
      expect(build(:job, expiry_date: 1.day.ago).is_expired?).to be(true)
    end

    it "returns false when the expiry date is today or in the future" do
      expect(build(:job, expiry_date: Date.tomorrow).is_expired?).to be(false)
    end
  end

  describe "#user_owner_or_admin" do
    let(:owner) { create(:user, :company) }
    let(:job) { create(:job, user: owner) }

    it "allows the owner" do
      expect(job.user_owner_or_admin(owner)).to be(true)
    end

    it "allows an administrator" do
      expect(job.user_owner_or_admin(create(:user, :admin))).to be(true)
    end

    it "denies another user and a nil user" do
      expect(job.user_owner_or_admin(create(:user, :company))).to be(false)
      expect(job.user_owner_or_admin(nil)).to be_falsey
    end
  end

  describe "#tag_list" do
    it "normalizes, deduplicates and assigns comma-separated tags" do
      job = create(:job)
      job.tag_list = " Ruby, Rails, ruby "

      expect(job.tags.pluck(:name)).to match_array(%w[ruby rails])
      expect(job.tag_list).to eq("ruby, rails")
    end
  end

  describe ".order_list" do
    let!(:older_job) { create(:job, created_at: 2.days.ago, title: "Older") }
    let!(:newer_job) { create(:job, created_at: 1.day.ago, title: "Newer") }

    it "orders newest first by default" do
      expect(described_class.order_list(nil).to_a).to eq([newer_job, older_job])
    end

    it "orders by title when requested" do
      expect(described_class.order_list("by_title").to_a).to eq([newer_job, older_job])
    end

    it "orders oldest first for other sort values" do
      expect(described_class.order_list("oldest").to_a).to eq([older_job, newer_job])
    end
  end

  describe "price predicates" do
    %w[free basic pro].each do |price_name|
      it "identifies the #{price_name} price" do
        price = JobPrice.create!(name: price_name.titleize, internal_name: price_name, value: 0, value_with_taxes: 0)
        job = build(:job, job_price: price)

        expect(job.public_send("is_#{price_name}_price?")).to be(true)
      end
    end
  end

  describe ".close_expired_jobs" do
    it "closes active jobs whose expiry date has passed" do
      expired_job = create(:job, open: true, expiry_date: 1.day.ago)
      current_job = create(:job, open: true, expiry_date: Date.tomorrow)

      described_class.close_expired_jobs

      expect(expired_job.reload.open).to be(false)
      expect(current_job.reload.open).to be(true)
    end
  end
end
