require "rails_helper"

RSpec.describe ModelMailer, type: :mailer do
  let(:company) { create(:user, :company) }
  let(:candidate) { create(:user, :candidate) }
  let(:job) { create(:job, user: company, external_mail: "recruitment@example.test") }

  describe ".new_job" do
    let(:mail) { described_class.new_job(company, job) }

    it "delivers to the company" do
      expect(mail.to).to eq([company.email])
    end

    it "uses the WAH sender address" do
      expect(mail.from).to eq(["hello@wearehiring.io"])
    end

    it "includes the job title in the subject" do
      expect(mail.subject).to eq("Tu oferta #{job.title} ha sido publicada! 🚀")
    end
  end

  describe ".new_candidate" do
    let(:mail) { described_class.new_candidate(candidate, job) }

    it "delivers to the company that owns the job" do
      expect(mail.to).to eq([company.email])
    end

    it "uses the translated subject with the job title" do
      expect(mail.subject).to eq(I18n.t("notifiers.new_candidate_subject", job_title: job.title))
    end

    it "does not build an email after the candidate limit is exceeded" do
      allow(job.inscriptions).to receive(:count).and_return(101)

      expect(described_class.new_candidate(candidate, job).message).to be_a(ActionMailer::Base::NullMail)
    end
  end

  describe ".successfully_inscribed" do
    let(:mail) { described_class.successfully_inscribed(candidate, job) }

    it "delivers to the candidate" do
      expect(mail.to).to eq([candidate.email])
    end

    it "uses the translated subject with the job details" do
      expect(mail.subject).to eq(
        I18n.t("notifiers.applied_to_title", job_title: job.title, job_location: job.location)
      )
    end
  end

  describe ".new_job_scrapping" do
    let(:mail) { described_class.new_job_scrapping(company, job) }

    it "delivers to the external contact address" do
      expect(mail.to).to eq([job.external_mail])
    end

    it "sets a subject" do
      expect(mail.subject).to be_present
    end
  end

  describe ".new_candidate_hidden" do
    it "notifies the company that owns the job" do
      mail = described_class.new_candidate_hidden(job)

      expect(mail.to).to eq([company.email])
    end
  end

  describe ".welcome_company and .welcome_candidate" do
    it "sends the welcome message to a company" do
      mail = described_class.welcome_company(company)

      expect(mail.to).to eq([company.email])
      expect(mail.subject).to eq(I18n.t("notifiers.welcome_wah"))
    end

    it "sends the welcome message to a candidate" do
      mail = described_class.welcome_candidate(candidate)

      expect(mail.to).to eq([candidate.email])
      expect(mail.subject).to eq(I18n.t("notifiers.welcome_wah"))
    end
  end

  describe ".update_inscription_status" do
    it "sends the status update to the candidate" do
      inscription = create(:inscription, user: candidate, job: job, status: :finalist)
      mail = described_class.update_inscription_status(inscription, job)

      expect(mail.to).to eq([candidate.email])
      expect(mail.subject).to eq(I18n.t("notifiers.status_update_title", job_title: job.title, inscription_status: I18n.t("inscriptions.finalist")) )
    end
  end
end
