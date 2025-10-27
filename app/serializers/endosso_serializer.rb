class EndossoSerializer < ActiveModel::Serializer
  attributes :id, :tipo, :data_emissao, :importancia_segurada, :fim_vigencia,
             :cancelado, :endosso_cancelado_id, :endosso_cancelador_id
             
  belongs_to :apolice
  belongs_to :endosso_cancelado, optional: true
  has_one :endosso_cancelador

  def cancelado
    object.cancelado?
  end

  def endosso_cancelador_id
    object.endosso_cancelador&.id
  end
end