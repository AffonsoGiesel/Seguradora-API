# API de Apólices e Endossos

Esta aplicação é uma API para gerenciamento de apólices de seguro e seus endossos.

## Setup

### Requisitos

- Ruby 3.2.2
- Rails 7.2
- PostgreSQL

### Instalação

1. Clone o repositório:
```bash
git clone [URL_DO_REPOSITORIO]
cd seguradora_api
```

2. Instale as dependências:
```bash
bundle install
```

3. Configure o banco de dados:
```bash
rails db:create
rails db:migrate
```

4. Inicie o servidor:
```bash
rails server
```

## Docker

Para rodar a aplicação usando Docker:

```bash
docker-compose build
docker-compose up
```

## Endpoints

### Apólices

#### Criar Apólice
```
POST /apolices
```
Payload:
```json
{
  "apolice": {
    "numero": "12345",
    "data_emissao": "2025-10-26",
    "inicio_vigencia": "2025-10-26",
    "fim_vigencia": "2026-10-26",
    "importancia_segurada": 100000.00,
    "lmg": 100000.00
  }
}
```

#### Listar Apólices
```
GET /apolices
```

#### Consultar Apólice
```
GET /apolices/:id
```

### Endossos

#### Criar Endosso
```
POST /apolices/:apolice_id/endossos
```
Payload:
```json
{
  "endosso": {
    "importancia_segurada": 150000.00,
    "data_emissao": "2025-10-26"
  }
}
```

O tipo do endosso será determinado automaticamente com base nas alterações solicitadas.

#### Listar Endossos de uma Apólice
```
GET /apolices/:apolice_id/endossos
```

#### Consultar Endosso
```
GET /endossos/:id
```

#### Cancelar Endosso
```
POST /apolices/:apolice_id/endossos/:id/cancelar
```

## Regras de Negócio

### Tipos de Endosso

- **aumento_is**: Aumenta a importância segurada
- **reducao_is**: Reduz a importância segurada
- **alteracao_vigencia**: Altera o fim da vigência
- **aumento_is_alteracao_vigencia**: Aumenta a IS e altera o fim da vigência
- **reducao_is_alteracao_vigencia**: Reduz a IS e altera o fim da vigência
- **cancelamento**: Cancela o último endosso válido

### Validações

- LMG não pode ficar negativo
- Fim da vigência não pode ser anterior ao início
- Início da vigência pode ser no máximo 30 dias antes ou depois da data de emissão
- Apólices e endossos são imutáveis (apenas criação e consulta são permitidas)

### Cancelamento

- Um endosso de cancelamento anula o último endosso válido
- Se o cancelamento tornar a apólice inválida, ela será marcada como BAIXADA

## Testes

Para rodar a suite de testes:

```bash
bundle exec rspec
```

## Collection Postman

A collection do Postman com todos os endpoints está disponível em:
```
/postman/Seguradora_API.postman_collection.json
```

Importe a collection e o environment no Postman para testar a API.