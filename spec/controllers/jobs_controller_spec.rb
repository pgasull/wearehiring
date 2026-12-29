require "rails_helper"

RSpec.describe "Public jobs", type: :request do
  describe "GET /" do
    it "renders the public job listing" do
      get root_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /digital-jobs/:id" do
    it "renders an active job" do
      job = create(:job, open: true)

      get job_path(job)

      expect(response).to have_http_status(:ok)
    end

    it "redirects legacy job URLs to the canonical listing URL" do
      job = create(:job)

      get "/jobs/#{job.friendly_id}"

      expect(response).to have_http_status(:moved_permanently)
      expect(response).to redirect_to("/digital-jobs/#{job.friendly_id}")
    end
  end

  describe "GET /api/v1/jobs" do
    it "returns a successful API response" do
      get "/api/v1/jobs", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")
    end
  end
end
