class ApolicesController < ApplicationController
  before_action :set_apolice, only: [:show, :cancelar]

  def index
    @apolices = Apolice.all
    render json: @apolices
  end

  def show
    render json: @apolice, include: :endossos
  end

  def create
    @apolice = Apolice.new(apolice_params)
    @apolice.lmg = @apolice.importancia_segurada
    @apolice.status = "ATIVA"

    if @apolice.save
      render json: @apolice, status: :created
    else
      render json: { errors: @apolice.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def cancelar
    if @apolice.status == "BAIXADA"
      return render json: { error: "Apólice já está baixada" }, status: :unprocessable_entity
    end

    endosso = @apolice.endossos.build(
      tipo: "cancelamento_apolice",
      data_emissao: Date.today
    )

    begin
      ActiveRecord::Base.transaction do
        if endosso.save
          @apolice.update!(status: "BAIXADA", lmg: 0)
          render json: { message: "Apólice cancelada com sucesso", apolice: @apolice, endosso: endosso }, status: :ok
        else
          render json: { errors: endosso.errors.full_messages }, status: :unprocessable_entity
        end
      end
    rescue ActiveRecord::RecordInvalid => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def set_apolice
    @apolice = Apolice.find(params[:id])
  end

  def apolice_params
    params.require(:apolice).permit(:numero, :data_emissao, :inicio_vigencia, :fim_vigencia, :importancia_segurada)
  end
end
