
class ExamResultSubject < ApplicationRecord
  belongs_to :exam_result, inverse_of: :exam_result_subjects

  before_validation :calculate_combined_marks
before_validation :set_zero_practical_marks

  validates :subject_name, presence: true

  validates :theory_full_marks,
            :theory_pass_marks,
            :theory_obtained_marks,
            :practical_full_marks,
            :practical_pass_marks,
            :practical_obtained_marks,
            numericality: { greater_than_or_equal_to: 0 }

  validate :marks_within_limits
  validate :unique_subject_per_exam_result

  private
  def set_zero_practical_marks
  unless ["Geography", "Home Science"].include?(subject_name)
    self.practical_full_marks = 0
    self.practical_pass_marks = 0
    self.practical_obtained_marks = 0
  end
end

  def calculate_combined_marks
    self.full_marks =
      theory_full_marks.to_d + practical_full_marks.to_d

    self.pass_marks =
      theory_pass_marks.to_d + practical_pass_marks.to_d

    self.obtained_marks =
      theory_obtained_marks.to_d + practical_obtained_marks.to_d
  end

  def unique_subject_per_exam_result
    return if exam_result.nil? || subject_name.blank?

    current_name = subject_name.strip.downcase

    duplicates = exam_result.exam_result_subjects.any? do |subject|
      !subject.equal?(self) &&
        !subject.marked_for_destruction? &&
        subject.subject_name.to_s.strip.downcase == current_name
    end

    if duplicates
      errors.add(:subject_name, "has already been added for this exam")
    end
  end

  def marks_within_limits
    {
      theory_obtained_marks: theory_full_marks,
      theory_pass_marks: theory_full_marks,
      practical_obtained_marks: practical_full_marks,
      practical_pass_marks: practical_full_marks
    }.each do |field, maximum|
      next if maximum.nil?

      if public_send(field).to_d > maximum.to_d
        errors.add(field, "cannot exceed its full marks")
      end
    end
  end
end
