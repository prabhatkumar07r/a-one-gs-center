
class Admin::ResultsController < AdminController

  before_action :set_result,
                only: [:show, :edit, :update, :destroy, :publish, :unpublish]

  def index
    @results = ExamResult.includes(:exam_result_subjects)
                         .order(created_at: :desc)
  end

  def show
  end

  def new
    @result = ExamResult.new

    3.times do
      @result.exam_result_subjects.build
    end
  end

  def create
    @result = ExamResult.new(result_params)

    if @result.save
      redirect_to admin_result_path(@result),
                  notice: "Result created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    if @result.exam_result_subjects.empty?
      3.times do
        @result.exam_result_subjects.build
      end
    end
  end

  def update
    if @result.update(result_params)
      redirect_to admin_result_path(@result),
                  notice: "Result updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @result.destroy!

    redirect_to admin_results_path,
                notice: "Result deleted successfully."
  end

  def publish
    @result.publish!

    redirect_to admin_result_path(@result),
                notice: "Result published successfully."
  end

  def unpublish
    @result.unpublish!

    redirect_to admin_result_path(@result),
                notice: "Result unpublished successfully."
  end

    def bulk_publish
    results = ExamResult.where(
      exam_name: params[:exam_name],
      exam_year: params[:exam_year]
    )

    if results.empty?
      redirect_to admin_results_path,
                  alert: "No results found for selected exam."
      return
    end

    count = results.count

    ExamResult.transaction do
      results.find_each do |result|
        result.publish!
      end
    end

    redirect_to admin_results_path,
                notice: "#{count} student results published successfully."

  rescue ActiveRecord::RecordInvalid => e
    redirect_to admin_results_path,
                alert: "Bulk publish failed: #{e.record.errors.full_messages.to_sentence}"
  end

  def bulk_unpublish
    results = ExamResult.where(
      exam_name: params[:exam_name],
      exam_year: params[:exam_year]
    )

    if results.empty?
      redirect_to admin_results_path,
                  alert: "No results found for selected exam."
      return
    end

    count = results.count

    ExamResult.transaction do
      results.find_each do |result|
        result.unpublish!
      end
    end

    redirect_to admin_results_path,
                notice: "#{count} student results unpublished successfully."

  rescue ActiveRecord::RecordInvalid => e
    redirect_to admin_results_path,
                alert: "Bulk unpublish failed: #{e.record.errors.full_messages.to_sentence}"
  end

  private

  def set_result
    @result = ExamResult.find(params[:id])
  end

  def result_params
    params.require(:exam_result).permit(
      :roll_number,
      :student_name,
      :father_name,
      :mother_name,
      :exam_name,
      :exam_year,
      :exam_date,
      :school_name,
      :rank,
      :grade,
      :remarks,
      :marksheet_file,
      
      exam_result_subjects_attributes: [
        :id,
        :subject_name,

        :theory_full_marks,
        :theory_pass_marks,
        :theory_obtained_marks,

        :practical_full_marks,
        :practical_pass_marks,
        :practical_obtained_marks,

        :full_marks,
        :pass_marks,
        :obtained_marks,

        :position,
        :remarks,
        :_destroy
      ]

    )
  end

end
