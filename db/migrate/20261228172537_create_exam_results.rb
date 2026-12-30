
class CreateExamResults < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_results do |t|
      t.string :roll_number, null: false
      t.string :student_name, null: false
      t.string :father_name
      t.string :mother_name

      t.string :exam_name, null: false
      t.string :exam_year, null: false
      t.date :exam_date

      t.string :school_name, default: "A ONE GS CENTER"
      t.string :rank

      t.decimal :total_marks, precision: 10, scale: 2, default: 0
      t.decimal :obtained_marks, precision: 10, scale: 2, default: 0
      t.decimal :percentage, precision: 7, scale: 2, default: 0

      t.string :grade
      t.text :remarks

      t.boolean :published, default: false, null: false
      t.datetime :published_at

      t.timestamps
    end

    add_index :exam_results,
              [:roll_number, :exam_name, :exam_year],
              unique: true,
              name: "idx_exam_results_roll_exam_year"

    add_index :exam_results, :published

    create_table :exam_result_subjects do |t|
      t.references :exam_result,
                   null: false,
                   foreign_key: { on_delete: :cascade }

      t.string :subject_name, null: false
      t.decimal :full_marks, precision: 8, scale: 2, default: 100
      t.decimal :pass_marks, precision: 8, scale: 2, default: 33
      t.decimal :obtained_marks, precision: 8, scale: 2, default: 0

      t.integer :position, default: 1
      t.string :remarks

      t.timestamps
    end

    add_index :exam_result_subjects,
              [:exam_result_id, :position],
              name: "idx_exam_result_subjects_position"
  end
end
