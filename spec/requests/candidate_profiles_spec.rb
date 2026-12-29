require "rails_helper"

RSpec.describe "Candidate profiles", type: :request do
  let(:candidate) { create(:user, user_type: UserType.find_or_create_by!(internal_name: "candidate") { |type| type.name = "Candidate" }, name: "Original name") }

  before { sign_in candidate }

  it "renders the signed-in candidate profile" do
    get "/candidates/user_profiles/#{candidate.id}"

    expect(response).to have_http_status(:ok)
  end

  it "updates permitted profile fields" do
    patch "/candidates/user_profiles/#{candidate.id}", params: { user: { name: "Updated name" } }

    expect(candidate.reload.name).to eq("Updated name")
    expect(response).to be_redirect
  end

  it "does not update fields outside the permitted profile attributes" do
    patch "/candidates/user_profiles/#{candidate.id}", params: { user: { admin: true } }

    expect(candidate.reload.admin).not_to be(true)
  end
end
