require 'rails_helper'

RSpec.describe "Endossos API", type: :request do
  let!(:apolice) do
    Apolice.create!(
      numero: "7777",
      data_emissao: Date.today,
      inicio_vigencia: Date.today,
      fim_vigencia: Date.today + 1.year,
      importancia_segurada: 100_000,
      lmg: 100_000,
      status: "ATIVA"
    )
  end

  describe "POST /apolices/:apolice_id/endossos" do
    it "cria um endosso de aumento de IS e atualiza o LMG" do
      post "/apolices/#{apolice.id}/endossos", params: {
        endosso: {
          tipo: "aumento_is",
          importancia_segurada: 120_000,
          data_emissao: Date.today
        }
      }

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["tipo"]).to eq("aumento_is")

      apolice.reload
      expect(apolice.lmg).to eq(120_000.0)
    end
  end

  describe "POST /apolices/:apolice_id/endossos/:id/cancelar" do
    it "cancela o endosso e reverte o LMG da apólice" do
      # Cria o endosso de aumento primeiro
      endosso = apolice.endossos.create!(
        tipo: "aumento_is",
        data_emissao: Date.today,
        importancia_segurada: 120_000
      )
      apolice.update(lmg: 120_000)

      # Agora cancela esse endosso
      post "/apolices/#{apolice.id}/endossos/#{endosso.id}/cancelar"

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)

      expect(body["tipo"]).to eq("cancelamento")
      expect(body["endosso_cancelado_id"]).to eq(endosso.id)

      apolice.reload
      expect(apolice.lmg).to eq(100_000.0)
      expect(apolice.status).to eq("ATIVA")
    end
  end
end
