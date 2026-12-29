require "rails_helper"

RSpec.describe Inscription, type: :model do
  describe "associations" do
    it { expect(described_class.reflect_on_association(:job).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:user).macro).to eq(:belongs_to) }
  end

  describe "validations" do
    subject(:inscription) { build(:inscription, job: job, user: user) }

    let(:job) { create(:job) }
    let(:user) { create(:user, :candidate) }

    it "prevents a candidate applying to the same job twice" do
      create(:inscription, job: job, user: user)

      expect(inscription).not_to be_valid
      expect(inscription.errors.of_kind?(:job_id, :taken)).to be(true)
    end

    it "allows the same candidate to apply to a different job" do
      create(:inscription, job: job, user: user)
      inscription.job = create(:job)

      expect(inscription).to be_valid
    end
  end

  describe "status enum" do
    it "defines the supported statuses" do
      expect(described_class.statuses).to eq("discarded" => 0, "in_process" => 1, "finalist" => 2)
    end
  end

  describe "scopes" do
    let(:candidate) { create(:user, :candidate, resident_country_code: "ES", experience: "6-10 years") }
    let(:other_candidate) { create(:user, :candidate, resident_country_code: "GB", experience: "2-6 years") }
    let(:job) { create(:job) }
    let!(:spanish_inscription) { create(:inscription, job: job, user: candidate, status: :finalist, recommended: true) }
    let!(:british_inscription) { create(:inscription, job: create(:job), user: other_candidate, status: :in_process, recommended: false) }

    it "filters by candidate country" do
      expect(described_class.by_country_code("ES")).to contain_exactly(spanish_inscription)
    end

    it "filters by candidate experience" do
      expect(described_class.by_experience("6-10 years")).to contain_exactly(spanish_inscription)
    end

    it "filters by status" do
      expect(described_class.by_status("finalist")).to contain_exactly(spanish_inscription)
    end

    it "filters by recommendation" do
      expect(described_class.by_recommended(true)).to contain_exactly(spanish_inscription)
    end
  end
end
