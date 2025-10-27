require 'rails_helper'

RSpec.describe "Endossos", type: :request do
  let!(:apolice) do
    Apolice.create!(
      numero: "99999",
      data_emissao: "2025-10-20",
      inicio_vigencia: "2025-10-21",
      fim_vigencia: "2026-10-21",
      importancia_segurada: 100000.0,
      lmg: 100000.0
    )
  end

  describe "POST /apolices/:apolice_id/endossos" do
    it "cria um endosso de aumento de importância segurada" do
      params = { endosso: { tipo: "aumento_is", importancia_segurada: 120000.0 } }

      post "/apolices/#{apolice.id}/endossos", params: params

      expect(response).to have_http_status(:created)
      apolice.reload
      expect(apolice.lmg).to eq(120000.0)
    end

    it "cria um endosso de redução de importância segurada" do
      params = { endosso: { tipo: "reducao_is", importancia_segurada: 80000.0 } }

      post "/apolices/#{apolice.id}/endossos", params: params

      expect(response).to have_http_status(:created)
      apolice.reload
      expect(apolice.lmg).to eq(80000.0)
    end

    it "cria um endosso de alteração de vigência" do
      nova_data = "2027-10-21"
      params = { endosso: { tipo: "alteracao_vigencia", fim_vigencia: nova_data } }

      post "/apolices/#{apolice.id}/endossos", params: params

      expect(response).to have_http_status(:created)
      apolice.reload
      expect(apolice.fim_vigencia.to_s).to eq(nova_data)
    end

    it "cria um endosso combinado (aumento_is_alteracao_vigencia)" do
      params = {
        endosso: {
          tipo: "aumento_is_alteracao_vigencia",
          importancia_segurada: 150000.0,
          fim_vigencia: "2027-01-01"
        }
      }

      post "/apolices/#{apolice.id}/endossos", params: params

      expect(response).to have_http_status(:created)
      apolice.reload
      expect(apolice.lmg).to eq(150000.0)
      expect(apolice.fim_vigencia.to_s).to eq("2027-01-01")
    end
  end

  describe "POST /apolices/:apolice_id/endossos/:id/cancelar" do
    it "cancela o último endosso e reverte o LMG" do
      endosso = apolice.endossos.create!(
        tipo: "aumento_is",
        importancia_segurada: 130000.0,
        data_emissao: Date.today
      )

      post "/apolices/#{apolice.id}/endossos/#{endosso.id}/cancelar"

      expect(response).to have_http_status(:created)
      apolice.reload
      expect(apolice.lmg).to eq(100000.0)
    end
  end
end
