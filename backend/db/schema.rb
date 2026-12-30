# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_30_090133) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "employees", force: :cascade do |t|
    t.string "employee_code", null: false
    t.string "full_name", null: false
    t.string "email", null: false
    t.string "country", null: false
    t.string "department", null: false
    t.string "job_title", null: false
    t.string "level", null: false
    t.string "currency", null: false
    t.decimal "annual_base_salary", precision: 14, scale: 2, null: false
    t.decimal "salary_usd", precision: 14, scale: 2, null: false
    t.date "hired_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country", "department"], name: "index_employees_on_country_and_department"
    t.index ["currency"], name: "index_employees_on_currency"
    t.index ["department"], name: "index_employees_on_department"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["employee_code"], name: "index_employees_on_employee_code", unique: true
    t.index ["level"], name: "index_employees_on_level"
    t.index ["salary_usd"], name: "index_employees_on_salary_usd"
  end

  create_table "fx_rates", force: :cascade do |t|
    t.string "currency", null: false
    t.decimal "rate_to_usd", precision: 12, scale: 6, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["currency"], name: "index_fx_rates_on_currency", unique: true
  end

  create_table "salary_revisions", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.decimal "old_salary", precision: 14, scale: 2
    t.decimal "new_salary", precision: 14, scale: 2
    t.decimal "old_salary_usd", precision: 14, scale: 2
    t.decimal "new_salary_usd", precision: 14, scale: 2
    t.string "currency"
    t.string "reason", null: false
    t.datetime "changed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_salary_revisions_on_employee_id"
  end

  add_foreign_key "employees", "fx_rates", column: "currency", primary_key: "currency"
  add_foreign_key "salary_revisions", "employees"
  add_foreign_key "salary_revisions", "fx_rates", column: "currency", primary_key: "currency"
end
