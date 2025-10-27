class Apolice < ApplicationRecord
  has_many :endossos, dependent: :restrict_with_exception

  validates :numero, presence: true, uniqueness: true
  validates :data_emissao, :inicio_vigencia, :fim_vigencia, :importancia_segurada, :lmg, presence: true
  validates :importancia_segurada, numericality: { greater_than: 0 }
  validates :lmg, numericality: { greater_than_or_equal_to: 0 }

  enum :status, { ATIVA: 'ATIVA', BAIXADA: 'BAIXADA' }

  validate :validar_datas
  
  def endossos_validos
    endossos.select(&:valido?)
  end

  def ultimo_endosso_valido
    endossos_validos.last
  end

  private

  def validar_datas
    if fim_vigencia < inicio_vigencia
      errors.add(:fim_vigencia, "não pode ser anterior ao início da vigência")
    end
    if (inicio_vigencia - data_emissao).abs > 30
      errors.add(:inicio_vigencia, "deve estar no máximo 30 dias distante da data de emissão")
    end
  end
end
