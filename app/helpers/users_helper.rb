# frozen_string_literal: true

module UsersHelper
  def user_inscribed_to(job)
    return @inscribed_job_ids.include?(job.id) if defined?(@inscribed_job_ids) && @inscribed_job_ids

    current_user.inscriptions.any? { |inscription| inscription.job_id == job.id }
  end

  def profile_is_completed(current_user)
    %w( picture_url profile_url phone current_position ).all? { |attr| current_user[attr].present? }
  end

  def minimum_profile(current_user)
    %w( profile_url phone ).all? { |attr| current_user[attr].present? }
  end
end
