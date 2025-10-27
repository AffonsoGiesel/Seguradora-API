require 'rails_helper'

RSpec.describe "Apolices API", type: :request do
  let!(:apolice) do
    Apolice.create!(
      numero: "321",
      data_emissao: Date.today,
      inicio_vigencia: Date.today,
      fim_vigencia: Date.today + 1.year,
      importancia_segurada: 100_000,
      lmg: 100_000,
      status: "ATIVA"
    )
  end

  describe "POST /apolices/:id/cancelar" do
    it "cancela a apólice e cria um endosso de cancelamento" do
      post "/apolices/#{apolice.id}/cancelar"
      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body["apolice"]["status"]).to eq("BAIXADA")
      expect(body["apolice"]["lmg"]).to eq("0.0")
      expect(body["endosso"]["tipo"]).to eq("cancelamento_apolice")
    end
  end
end
