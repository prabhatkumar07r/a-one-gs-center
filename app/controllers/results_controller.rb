class ResultsController < ApplicationController

  skip_before_action :authenticate_user!, raise: false

  def index
    generate_captcha
  end

  def search
    captcha = session[:result_captcha]

    valid_captcha =
      captcha.present? &&
      captcha["expires_at"].to_i >= Time.current.to_i &&
      params[:captcha_answer].to_s.strip == captcha["answer"].to_s

    unless valid_captcha
      generate_captcha
      flash.now[:alert] = "Wrong or expired CAPTCHA. Please try again."
      return render :index, status: :unprocessable_entity
    end

    roll_number = params[:roll_number].to_s.strip.upcase

    if roll_number.blank?
      generate_captcha
      flash.now[:alert] = "Please enter your Roll Number."
      return render :index, status: :unprocessable_entity
    end

    @results = ExamResult.published
                         .includes(:exam_result_subjects)
                         .where(roll_number: roll_number)
                         .order(exam_year: :desc, created_at: :desc)

    session.delete(:result_captcha)

    if @results.empty?
      generate_captcha
      flash.now[:alert] = "No published result found for this Roll Number."
      return render :index, status: :not_found
    end

    session[:verified_result_ids] = @results.map(&:id)
    session[:result_verified_at] = Time.current.to_i
  end

  def download
    verified_ids = session[:verified_result_ids]
    verified_at = session[:result_verified_at].to_i

    verification_valid =
      verified_ids.is_a?(Array) &&
      verified_ids.include?(params[:id].to_i) &&
      verified_at.positive? &&
      verified_at >= 15.minutes.ago.to_i

    unless verification_valid
      session.delete(:verified_result_ids)
      session.delete(:result_verified_at)
      redirect_to public_results_path,
                  alert: "Please verify your Roll Number again."
      return
    end

    result = ExamResult.published.find_by(id: params[:id])

    unless result && result.marksheet_file.attached?
      redirect_to public_results_path,
                  alert: "Original marksheet is not available."
      return
    end

    blob = result.marksheet_file.blob

    send_data blob.download,
              filename: blob.filename.to_s,
              type: blob.content_type,
              disposition: "attachment"
  end

  private

  def generate_captcha
    first_number = rand(1..20)
    second_number = rand(1..20)

    session[:result_captcha] = {
      "first" => first_number,
      "second" => second_number,
      "answer" => (first_number + second_number).to_s,
      "expires_at" => 5.minutes.from_now.to_i
    }

    @captcha_question = "#{first_number} + #{second_number}"
  end

end