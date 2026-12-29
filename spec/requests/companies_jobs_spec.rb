require "rails_helper"

RSpec.describe "Company job management", type: :request do
  let(:company) { create(:user, user_type: UserType.find_or_create_by!(internal_name: "company") { |type| type.name = "Company" }) }

  before do
    sign_in company
    create(:category, :product_category)
    create(:job_type, :full_time_type)
    create(:level, :junior_level)
  end

  describe "GET /companies/jobs" do
    it "lists the signed-in company's jobs" do
      own_job = create(:job, user: company)
      create(:job, user: create(:user, :company))

      get "/companies/jobs"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(own_job.title)
    end
  end

  describe "GET /companies/jobs/new" do
    it "renders the new job form" do
      get "/companies/jobs/new"

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /companies/jobs/:id" do
    it "updates a paid job owned by the company" do
      price = JobPrice.create!(name: "Pro", internal_name: "pro", value: 100, value_with_taxes: 120)
      job = create(:job, user: company, job_price: price, title: "Original title")

      patch "/companies/jobs/#{job.id}", params: { job: { title: "Updated title" } }

      expect(job.reload.title).to eq("Updated title")
      expect(response).to be_redirect
    end

    it "does not update a free job through the paid update action" do
      job = create(:job, user: company, title: "Free job")

      patch "/companies/jobs/#{job.id}", params: { job: { title: "Changed title" } }

      expect(job.reload.title).to eq("Free job")
      expect(response).to be_redirect
    end
  end
end
