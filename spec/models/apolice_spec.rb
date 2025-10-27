require 'rails_helper'

RSpec.describe "Apólices", type: :request do
  describe "POST /apolices" do
    it "cria uma apólice válida" do
      params = {
        apolice: {
          numero: "12345",
          data_emissao: "2025-10-20",
          inicio_vigencia: "2025-10-21",
          fim_vigencia: "2026-10-21",
          importancia_segurada: 100000.0
        }
      }

      post "/apolices", params: params

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["numero"]).to eq("12345")
      expect(body["status"]).to eq("ATIVA")
      expect(body["lmg"]).to eq("100000.0")
    end
  end

  describe "POST /apolices/:id/cancelar" do
    it "cancela uma apólice ativa e cria um endosso de cancelamento" do
      apolice = Apolice.create!(
        numero: "55555",
        data_emissao: "2025-10-20",
        inicio_vigencia: "2025-10-21",
        fim_vigencia: "2026-10-21",
        importancia_segurada: 200000.0,
        lmg: 200000.0
      )

      post "/apolices/#{apolice.id}/cancelar"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["apolice"]["status"]).to eq("BAIXADA")
      expect(body["apolice"]["lmg"]).to eq("0.0")
      expect(body["endosso"]["tipo"]).to eq("cancelamento_apolice")
    end
  end
end
