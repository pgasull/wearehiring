require "rails_helper"

RSpec.describe "Blog posts", type: :request do
  describe "public pages" do
    it "renders the blog index" do
      get "/blog"

      expect(response).to have_http_status(:ok)
    end

    it "renders a post using its friendly URL" do
      post = create(:post)

      get "/blog/#{post.friendly_id}"

      expect(response).to have_http_status(:ok)
    end
  end

  describe "administration" do
    let(:post_record) { create(:post) }

    it "allows an administrator to edit a post" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "admin") { |type| type.name = "Admin" })

      get "/blog/#{post_record.friendly_id}/edit"

      expect(response).to have_http_status(:ok)
    end

    it "updates a post for an administrator" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "admin") { |type| type.name = "Admin" })

      patch "/blog/#{post_record.friendly_id}", params: { post: { title: "Updated article" } }

      expect(post_record.reload.title).to eq("Updated article")
      expect(response).to be_redirect
    end

    it "rejects an unauthenticated edit request" do
      get "/blog/#{post_record.friendly_id}/edit"

      expect(response).to redirect_to(root_path)
    end

    it "rejects an authenticated non-admin update" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "candidate") { |type| type.name = "Candidate" })

      patch "/blog/#{post_record.friendly_id}", params: { post: { title: "Not allowed" } }

      expect(post_record.reload.title).not_to eq("Not allowed")
      expect(response).to redirect_to(root_path)
    end
  end
end
