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

ActiveRecord::Schema[8.1].define(version: 2026_03_24_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "doctors", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "npi", null: false
    t.string "password_digest", null: false
    t.string "specialty"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_doctors_on_email", unique: true
    t.index ["npi"], name: "index_doctors_on_npi", unique: true
  end

  create_table "lab_order_tests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lab_order_id", null: false
    t.bigint "lab_test_id", null: false
    t.datetime "updated_at", null: false
    t.index ["lab_order_id", "lab_test_id"], name: "index_lab_order_tests_on_lab_order_id_and_lab_test_id", unique: true
    t.index ["lab_order_id"], name: "index_lab_order_tests_on_lab_order_id"
    t.index ["lab_test_id"], name: "index_lab_order_tests_on_lab_test_id"
  end

  create_table "lab_orders", force: :cascade do |t|
    t.text "clinical_notes"
    t.datetime "created_at", null: false
    t.bigint "doctor_id", null: false
    t.string "external_order_id"
    t.bigint "laboratory_id", null: false
    t.date "patient_dob", null: false
    t.string "patient_id"
    t.string "patient_insurance_id"
    t.string "patient_name", null: false
    t.string "priority", default: "routine"
    t.datetime "resulted_at"
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["doctor_id"], name: "index_lab_orders_on_doctor_id"
    t.index ["external_order_id"], name: "index_lab_orders_on_external_order_id"
    t.index ["laboratory_id"], name: "index_lab_orders_on_laboratory_id"
    t.index ["status"], name: "index_lab_orders_on_status"
  end

  create_table "lab_results", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lab_order_id", null: false
    t.string "raw_format"
    t.text "raw_payload"
    t.datetime "received_at"
    t.jsonb "result_data", default: {}, null: false
    t.string "status", default: "preliminary", null: false
    t.datetime "updated_at", null: false
    t.datetime "verified_at"
    t.index ["lab_order_id"], name: "index_lab_results_on_lab_order_id"
    t.index ["result_data"], name: "index_lab_results_on_result_data", using: :gin
  end

  create_table "lab_tests", force: :cascade do |t|
    t.string "cpt_code"
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "laboratory_id", null: false
    t.string "loinc_code"
    t.string "name", null: false
    t.decimal "price", precision: 8, scale: 2
    t.datetime "updated_at", null: false
    t.index ["laboratory_id"], name: "index_lab_tests_on_laboratory_id"
  end

  create_table "laboratories", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "adapter_type", default: "rest", null: false
    t.text "api_key_encrypted"
    t.datetime "created_at", null: false
    t.string "endpoint_url"
    t.string "name", null: false
    t.string "order_format", default: "json", null: false
    t.string "result_format", default: "json", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "lab_order_tests", "lab_orders"
  add_foreign_key "lab_order_tests", "lab_tests"
  add_foreign_key "lab_orders", "doctors"
  add_foreign_key "lab_orders", "laboratories"
  add_foreign_key "lab_results", "lab_orders"
  add_foreign_key "lab_tests", "laboratories"
end
