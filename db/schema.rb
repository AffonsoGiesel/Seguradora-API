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

ActiveRecord::Schema[7.2].define(version: 2025_10_23_194427) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "apolices", force: :cascade do |t|
    t.string "numero"
    t.date "data_emissao"
    t.date "inicio_vigencia"
    t.date "fim_vigencia"
    t.decimal "importancia_segurada"
    t.decimal "lmg"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["numero"], name: "index_apolices_on_numero", unique: true
  end

  create_table "endossos", force: :cascade do |t|
    t.bigint "apolice_id", null: false
    t.date "data_emissao"
    t.string "tipo"
    t.decimal "importancia_segurada"
    t.date "fim_vigencia"
    t.integer "endosso_cancelado_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["apolice_id"], name: "index_endossos_on_apolice_id"
  end

  add_foreign_key "endossos", "apolices"
end
