require "rails_helper"

RSpec.describe Jobs::JobScopes do
  describe "search scopes" do
    let!(:matching_job) { create(:job, title: "Senior Ruby Engineer", location: "Barcelona") }
    let!(:other_job) { create(:job, title: "Product Designer", location: "London") }

    it "searches public job fields case-insensitively" do
      expect(Job.search_for("RUBY")).to include(matching_job)
      expect(Job.search_for("RUBY")).not_to include(other_job)
    end

    it "includes the reference when searching a company's jobs" do
      matching_job.update!(reference: "unique-reference-123")

      expect(Job.search_my_jobs("UNIQUE-REFERENCE")).to include(matching_job)
      expect(Job.search_my_jobs("UNIQUE-REFERENCE")).not_to include(other_job)
    end
  end

  describe "filter scopes" do
    let!(:category) { create(:category, name: "Product") }
    let!(:job_type) { create(:job_type, name: "Full-time") }
    let!(:level) { create(:level, name: "Senior", internal_name: "senior") }
    let!(:matching_job) { create(:job, category: category, job_type: job_type, level: level, remote_ok: true) }
    let!(:other_job) { create(:job) }

    it "filters by category, job type and level" do
      expect(Job.by_category(category.id)).to contain_exactly(matching_job)
      expect(Job.by_job_type(job_type.id)).to contain_exactly(matching_job)
      expect(Job.by_level(level.id)).to contain_exactly(matching_job)
    end

    it "filters by owner, remote status and open status" do
      expect(Job.my_jobs(matching_job.user_id)).to include(matching_job)
      expect(Job.my_jobs(matching_job.user_id)).not_to include(other_job)
      expect(Job.is_remote(true)).to include(matching_job)
      expect(Job.by_active(true)).to include(matching_job)
    end

    it "finds other jobs in the same category" do
      related_job = create(:job, category: category)

      expect(Job.same_category(matching_job)).to include(related_job)
      expect(Job.same_category(matching_job)).not_to include(matching_job)
    end
  end
end
