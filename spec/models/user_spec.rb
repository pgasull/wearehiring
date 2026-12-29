require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { expect(described_class.reflect_on_association(:user_type).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }
    it { expect(described_class.reflect_on_association(:inscriptions).macro).to eq(:has_many) }
    it { expect(described_class.reflect_on_association(:skills).macro).to eq(:has_many) }
  end

  describe "role predicates" do
    it "recognizes candidate, company and admin roles" do
      expect(build(:user, :candidate).is_candidate?).to be(true)
      expect(build(:user, :company).is_company?).to be(true)
      expect(build(:user, :admin).is_admin?).to be(true)
    end

    it "returns false for a different role" do
      expect(build(:user, :candidate).is_company?).to be(false)
    end
  end

  describe ".candidates and .companies" do
    it "returns users matching the requested user type" do
      candidate = create(:user, :candidate)
      company = create(:user, :company)

      expect(described_class.candidates).to include(candidate)
      expect(described_class.candidates).not_to include(company)
      expect(described_class.companies).to include(company)
      expect(described_class.companies).not_to include(candidate)
    end
  end

  describe "#is_already_inscribed" do
    it "detects an existing application for a job" do
      user = create(:user, :candidate)
      job = create(:job)
      create(:inscription, user: user, job: job)

      expect(user.is_already_inscribed(job)).to be(true)
      expect(user.is_already_inscribed(create(:job))).to be(false)
    end
  end

  describe "#total_inscriptions_sum" do
    it "sums applications across the supplied jobs" do
      company = create(:user, :company)
      jobs = create_list(:job, 2, user: company)
      create(:inscription, job: jobs.first, user: create(:user, :candidate))
      create(:inscription, job: jobs.last, user: create(:user, :candidate))
      create(:inscription, job: jobs.last, user: create(:user, :candidate))

      expect(company.total_inscriptions_sum(jobs)).to eq(3)
    end
  end

  describe "#free_jobs_active" do
    it "returns only active jobs with the free price ID used by the application" do
      free_price = JobPrice.find_or_create_by!(id: 3) do |price|
        price.name = "Free"
        price.internal_name = "free"
        price.value = 0
        price.value_with_taxes = 0
      end
      paid_price = JobPrice.create!(name: "Basic", internal_name: "basic", value: 10, value_with_taxes: 12)
      company = create(:user, :company)
      free_job = create(:job, user: company, job_price: free_price, open: true)
      create(:job, user: company, job_price: paid_price, open: true)
      create(:job, user: company, job_price: free_price, open: false)

      expect(company.free_jobs_active).to contain_exactly(free_job)
    end
  end
end
