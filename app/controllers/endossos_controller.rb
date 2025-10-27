class EndossosController < ApplicationController
  before_action :set_apolice, only: [:index, :create, :cancelar]
  before_action :set_endosso, only: [:show]

  def index
    render json: @apolice.endossos
  end

  def show
    render json: @endosso
  end

  def create
    @endosso = @apolice.endossos.build(endosso_params)
    @endosso.data_emissao ||= Date.today
    
    if params[:endosso][:tipo] != 'cancelamento'
      determinar_tipo_endosso
    end

    ActiveRecord::Base.transaction do
      if @endosso.save
        aplicar_endosso(@endosso)
        render json: @endosso, status: :created
      else
        render json: { errors: @endosso.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end

  def cancelar
    endosso_original = @apolice.endossos.find_by(id: params[:id])

    return render json: { error: "Endosso não encontrado" }, status: :not_found unless endosso_original

    endosso_cancelamento = @apolice.endossos.build(
      tipo: "cancelamento",
      data_emissao: Date.today,
      endosso_cancelado_id: endosso_original.id
    )

    if endosso_cancelamento.save
      reverter_endosso(endosso_original)
      render json: endosso_cancelamento, status: :created
    else
      render json: { errors: endosso_cancelamento.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def determinar_tipo_endosso
    alterou_vigencia = @endosso.fim_vigencia.present? && @endosso.fim_vigencia != @apolice.fim_vigencia
    
    if @endosso.importancia_segurada.present?
      diferenca_is = @endosso.importancia_segurada - @apolice.importancia_segurada
      
      @endosso.tipo = if alterou_vigencia
        diferenca_is.positive? ? 'aumento_is_alteracao_vigencia' : 'reducao_is_alteracao_vigencia'
      else
        diferenca_is.positive? ? 'aumento_is' : 'reducao_is'
      end
    elsif alterou_vigencia
      @endosso.tipo = 'alteracao_vigencia'
    end
  end

  def aplicar_endosso(endosso)
    return if endosso.tipo == 'cancelamento'

    updates = {}
    
    if endosso.fim_vigencia.present?
      updates[:fim_vigencia] = endosso.fim_vigencia
    end

    if endosso.importancia_segurada.present?
      updates[:importancia_segurada] = endosso.importancia_segurada
      updates[:lmg] = endosso.importancia_segurada
    end

    endosso.apolice.update!(updates) if updates.any?
  end

  def set_apolice
    @apolice = Apolice.find(params[:apolice_id])
  end

  def set_endosso
    @endosso = Endosso.find(params[:id])
  end

  def endosso_params
    params.require(:endosso).permit(:data_emissao, :importancia_segurada, :fim_vigencia, :tipo, :endosso_cancelado_id)
  end

  def validar_endosso(endosso)
    if endosso.fim_vigencia.present? && endosso.fim_vigencia < @apolice.inicio_vigencia
      endosso.errors.add(:fim_vigencia, "não pode ser anterior ao início da vigência da apólice")
      return false
    end
    true
  end

  def aplicar_endosso(endosso)
    case endosso.tipo
    when "aumento_is", "reducao_is"
      @apolice.update(lmg: endosso.importancia_segurada)
    when "alteracao_vigencia"
      @apolice.update(fim_vigencia: endosso.fim_vigencia)
    when "aumento_is_alteracao_vigencia", "reducao_is_alteracao_vigencia"
      @apolice.update(lmg: endosso.importancia_segurada, fim_vigencia: endosso.fim_vigencia)
    end
  end

  def reverter_endosso(endosso_original)
    case endosso_original.tipo
    when "aumento_is", "reducao_is", "aumento_is_alteracao_vigencia", "reducao_is_alteracao_vigencia"
      @apolice.update(lmg: @apolice.importancia_segurada)
    when "alteracao_vigencia"
      @apolice.update(fim_vigencia: @apolice.fim_vigencia - 1.year)
    end
  end
end
