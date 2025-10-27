class Endosso < ApplicationRecord
  belongs_to :apolice
  belongs_to :endosso_cancelado, class_name: 'Endosso', optional: true
  has_one :endosso_cancelador, class_name: 'Endosso', foreign_key: 'endosso_cancelado_id'

  validates :tipo, presence: true, inclusion: { 
    in: %w[aumento_is reducao_is alteracao_vigencia aumento_is_alteracao_vigencia 
           reducao_is_alteracao_vigencia cancelamento cancelamento_apolice] 
  }
  validate :apolice_nao_baixada
  validate :fim_vigencia_nao_antes_da_apolice
  validate :validar_consistencia_endosso

  def cancelado?
    endosso_cancelador.present?
  end

  def valido?
    !cancelado? && tipo != 'cancelamento'
  end

  private

  def apolice_nao_baixada
    if apolice&.status == "BAIXADA"
      errors.add(:base, "Não é possível criar endosso em apólice baixada")
    end
  end

  def fim_vigencia_nao_antes_da_apolice
    return if fim_vigencia.blank? || apolice.blank?
    if fim_vigencia < apolice.inicio_vigencia
      errors.add(:fim_vigencia, "não pode ser anterior ao início da vigência da apólice")
    end
  end

  def validar_consistencia_endosso
    if tipo == 'cancelamento'
      if endosso_cancelado.nil?
        errors.add(:endosso_cancelado_id, "deve ser informado para endosso de cancelamento")
      elsif endosso_cancelado.cancelado?
        errors.add(:endosso_cancelado_id, "não pode cancelar um endosso já cancelado")
      end
    elsif tipo == 'cancelamento_apolice'
      return
    elsif endosso_cancelado.present?
      errors.add(:endosso_cancelado_id, "só deve ser informado para endossos de cancelamento")
    end
  end
end
