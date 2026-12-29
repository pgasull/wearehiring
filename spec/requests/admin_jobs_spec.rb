require "rails_helper"

RSpec.describe "Admin job management", type: :request do
  before { sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "admin") { |type| type.name = "Admin" }) }

  it "renders the admin jobs listing" do
    get "/admins/jobs"

    expect(response).to have_http_status(:ok)
  end

  it "allows an administrator to update a job" do
    job = create(:job, title: "Original title")

    patch "/admins/jobs/#{job.id}", params: { job: { title: "Admin updated title" } }

    expect(job.reload.title).to eq("Admin updated title")
    expect(response).to be_redirect
  end
end
