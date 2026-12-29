require "rails_helper"

RSpec.describe Comment, type: :model do
  it { expect(described_class.reflect_on_association(:post).macro).to eq(:belongs_to) }

  it "belongs to the post it comments on" do
    post = create(:post)
    comment = described_class.create!(post: post, name: "Candidate", comment: "Useful article")

    expect(comment.reload.post).to eq(post)
  end
end
