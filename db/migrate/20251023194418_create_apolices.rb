class CreateApolices < ActiveRecord::Migration[7.2]
  def change
    create_table :apolices do |t|
      t.string :numero
      t.date :data_emissao
      t.date :inicio_vigencia
      t.date :fim_vigencia
      t.decimal :importancia_segurada
      t.decimal :lmg
      t.string :status

      t.timestamps
    end
    add_index :apolices, :numero, unique: true
  end
end
