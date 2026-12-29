require "rails_helper"

RSpec.describe "Jobs API", type: :request do
  describe "GET /api/v1/jobs" do
    it "returns JSON" do
      get "/api/v1/jobs", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")
    end
  end

  describe "GET /api/v1/jobs/:id" do
    it "returns a job by its ID" do
      job = create(:job, open: true, expiry_date: nil)

      get "/api/v1/jobs/#{job.id}", headers: { "ACCEPT" => "application/json" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/json")
      expect(response.parsed_body["expiry_date"]).to be_nil
    end
  end
end
