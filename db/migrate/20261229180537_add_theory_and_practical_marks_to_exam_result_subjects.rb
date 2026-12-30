
class AddTheoryAndPracticalMarksToExamResultSubjects < ActiveRecord::Migration[8.1]
  def up
    add_column :exam_result_subjects, :theory_full_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    add_column :exam_result_subjects, :theory_pass_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    add_column :exam_result_subjects, :theory_obtained_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    add_column :exam_result_subjects, :practical_full_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    add_column :exam_result_subjects, :practical_pass_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    add_column :exam_result_subjects, :practical_obtained_marks, :decimal,
               precision: 8, scale: 2, default: 0, null: false

    execute <<~SQL
      UPDATE exam_result_subjects
      SET
        theory_full_marks = full_marks,
        theory_pass_marks = pass_marks,
        theory_obtained_marks = obtained_marks
    SQL
  end

  def down
    remove_column :exam_result_subjects, :theory_full_marks
    remove_column :exam_result_subjects, :theory_pass_marks
    remove_column :exam_result_subjects, :theory_obtained_marks
    remove_column :exam_result_subjects, :practical_full_marks
    remove_column :exam_result_subjects, :practical_pass_marks
    remove_column :exam_result_subjects, :practical_obtained_marks
  end
end
