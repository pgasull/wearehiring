# frozen_string_literal: true

class JobsController < ApplicationController
  before_action :set_job, only: [:show]

  def index
    filtered_jobs = Job.active.filter_by(params).order(created_at: :desc)
    @jobs_count = filtered_jobs.count
    @jobs = filtered_jobs
      .includes(:job_type, :category, :level, :skills, :partner)
      .page(params[:page])
      .per(15)

    if current_user&.is_candidate?
      @inscribed_job_ids = current_user.inscriptions.where(job_id: @jobs.map(&:id)).pluck(:job_id)
    end

    logo_job_ids = Job.active
      .where.not(avatar: nil)
      .select("DISTINCT ON (jobs.job_author) jobs.id")
      .order("jobs.job_author, jobs.id ASC")
    @last_jobs_with_logo = Job.where(id: logo_job_ids).order(:id).last(7)

    respond_to do |format|
      format.html
      format.js
    end
  end

  def show
    if request.path != job_path(@job)
      return redirect_to @job, :status => :moved_permanently
    end
    @inscriptions_count = @job.inscriptions.count
    @same_category_jobs = Job.active.same_category(@job).order('created_at DESC').take(3)
    if session.id.present?
      impressionist(@job)
    end
    @impressions = @job.impressionist_count
    @unique_impressions = @job.impressionist_count(filter: :session_hash)
  end

  private

  def set_job
    @job = Job.find(params[:id])

    rescue ActiveRecord::RecordNotFound
      redirect_to not_found_url
  end
end
