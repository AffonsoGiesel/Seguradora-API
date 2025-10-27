class ApoliceSerializer < ActiveModel::Serializer
  attributes :id, :numero, :data_emissao, :inicio_vigencia, :fim_vigencia,
             :importancia_segurada, :lmg, :status, :endossos_count

  has_many :endossos

  def endossos_count
    object.endossos.count
  end
end