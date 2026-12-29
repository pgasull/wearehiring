require "rails_helper"

RSpec.describe Post, type: :model do
  it { expect(described_class.reflect_on_association(:comments).macro).to eq(:has_many) }

  it "generates a friendly URL from its custom URL" do
    post = create(:post, custom_url: "engineering-culture-#{SecureRandom.hex(3)}")

    expect(post.friendly_id).to include("engineering-culture")
    expect(described_class.friendly.find(post.friendly_id)).to eq(post)
  end

  it "destroys associated comments when destroyed" do
    post = create(:post)
    comment = create(:comment, post: post)

    expect { post.destroy }.to change(Comment, :count).by(-1)
    expect(Comment.exists?(comment.id)).to be(false)
  end

  it "regenerates its friendly ID when the custom URL changes" do
    post = create(:post, custom_url: "original-#{SecureRandom.hex(3)}")
    original_slug = post.friendly_id

    post.update!(custom_url: "updated-#{SecureRandom.hex(3)}")

    expect(post.friendly_id).not_to eq(original_slug)
  end
end
