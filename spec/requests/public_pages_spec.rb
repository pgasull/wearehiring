require "rails_helper"

RSpec.describe "Public informational pages", type: :request do
  [
    "/about-us",
    "/pricing",
    "/how-it-works/companies",
    "/how-it-works/talent",
    "/legal/aviso_legal",
    "/legal/politicas_privacidad",
    "/legal/politicas_cookies"
  ].each do |path|
    it "renders #{path}" do
      get path

      expect(response).to have_http_status(:ok)
    end
  end
end
