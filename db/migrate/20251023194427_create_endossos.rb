class CreateEndossos < ActiveRecord::Migration[7.2]
  def change
    create_table :endossos do |t|
      t.references :apolice, null: false, foreign_key: true
      t.date :data_emissao
      t.string :tipo
      t.decimal :importancia_segurada
      t.date :fim_vigencia
      t.integer :endosso_cancelado_id

      t.timestamps
    end
  end
end
