
class ExamResult < ApplicationRecord
  has_one_attached :marksheet_file

  has_many :exam_result_subjects,
           -> { order(:position, :id) },
           dependent: :destroy,
           inverse_of: :exam_result

  accepts_nested_attributes_for :exam_result_subjects,
                                allow_destroy: true

  before_validation :normalize_roll_number
  before_validation :calculate_result

  validates :roll_number, presence: true
  validates :student_name, presence: true
  validates :exam_name, presence: true
  validates :exam_year, presence: true

  validates :roll_number,
            uniqueness: {
              scope: [:exam_name, :exam_year],
              case_sensitive: false
            }

  validates :total_marks,
            :obtained_marks,
            :percentage,
            numericality: { greater_than_or_equal_to: 0 }

  validate :validate_marksheet_file

  scope :published, -> { where(published: true) }
  scope :latest, -> { order(created_at: :desc) }

  def publish!
    update!(published: true, published_at: Time.current)
  end

  def unpublish!
    update!(published: false, published_at: nil)
  end

  private

  def normalize_roll_number
    self.roll_number = roll_number.to_s.strip.upcase if roll_number.present?
  end

  def calculate_result
    return unless association(:exam_result_subjects).loaded? ||
                  exam_result_subjects.any?

    valid_subjects = exam_result_subjects.reject(&:marked_for_destruction?)

    self.total_marks = valid_subjects.sum do |subject|
      subject.theory_full_marks.to_d +
        subject.practical_full_marks.to_d
    end

    self.obtained_marks = valid_subjects.sum do |subject|
      subject.theory_obtained_marks.to_d +
        subject.practical_obtained_marks.to_d
    end

    if total_marks.to_d.positive?
      self.percentage =
        (obtained_marks.to_d * 100 / total_marks.to_d).round(2)
    else
      self.percentage = 0
    end
  end

  def validate_marksheet_file
    return unless marksheet_file.attached?

    allowed_types = [
      "image/jpeg",
      "image/png",
      "application/pdf"
    ]

    unless allowed_types.include?(marksheet_file.blob.content_type)
      errors.add(:marksheet_file, "must be JPG, PNG or PDF format")
    end

    if marksheet_file.blob.byte_size > 5.megabytes
      errors.add(:marksheet_file, "must be smaller than 5 MB")
    end
  end
end
