from rest_framework import serializers
from .models import Evento, Localizacao
from django.utils import timezone
from datetime import datetime, timedelta

class LocalizacaoSerializer(serializers.ModelSerializer):
    """ Serializer para o modelo de Localizacao. """
    class Meta:
        model = Localizacao
        # Os campos são validados como obrigatórios pelo critério `required=True` do ModelForm/Serializer padrão.
        fields = ['tipo_logradouro', 'logradouro', 'numero', 'complemento', 'bairro', 'cidade', 'uf']

class EventoSerializer(serializers.ModelSerializer):
    """ Serializer para o modelo de Evento. """
    # Inclui o LocalizacaoSerializer para lidar com o objeto aninhado
    localizacao = LocalizacaoSerializer() 

    class Meta:
        model = Evento
        # Definindo todos os campos da história
        fields = [
            'id', 'nome', 'data_realizacao', 'horario_inicio', 'horario_fim', 
            'localizacao', 'responsavel', 'carga_horaria_minutos', 
            'emite_certificado', 'logotipo_url', 'resumo', 
            'quantidade_maxima_participantes', 'is_gratuito', 'preco_ingresso', 
            'visibilidade_habilitada'
        ]
        read_only_fields = ['id', 'logotipo_url', 'visibilidade_habilitada'] # logótipo é feito em outro endpoint

    # ----------------------------------------
    # Método para aplicar Critérios de Aceite
    # ----------------------------------------
    def validate(self, data):
        # FN001: Critério: O nome do evento não pode estar em branco, deve ter pelo menos 3 caracteres.
        if len(data.get('nome', '').strip()) < 3:
            raise serializers.ValidationError({"nome": "O nome do evento deve ter pelo menos 3 caracteres."})

        # FN001: Critério: A data de realização do evento não pode ser no dia anterior ao cadastro dele.
        if data.get('data_realizacao') < timezone.localdate():
            raise serializers.ValidationError({"data_realizacao": "A data de realização não pode ser no passado."})

        # FN001: Critério: O horário de fim deve ser superior em pelo menos 30 minutos do horário de início.
        start_time = data.get('horario_inicio')
        end_time = data.get('horario_fim')
        if start_time and end_time:
            # Converte Time para DateTime para fazer a comparação de diferença
            start_dt = datetime.combine(data['data_realizacao'], start_time)
            end_dt = datetime.combine(data['data_realizacao'], end_time)
            
            # Se o evento terminar no dia seguinte, a lógica é mais complexa, mas 
            # assumindo que é no mesmo dia para simplificar:
            if end_dt <= start_dt + timedelta(minutes=30):
                 raise serializers.ValidationError({"horario_fim": "O horário de fim deve ser superior em pelo menos 30 minutos do horário de início."})

        # FN001: Critério: A carga horária total mínima de um evento deve ser 30 min.
        if data.get('carga_horaria_minutos') < 30:
            raise serializers.ValidationError({"carga_horaria_minutos": "A carga horária total mínima de um evento deve ser 30 min."})

        # FN001: Critério: A quantidade mínima de um evento deve ser 5 pessoas.
        if data.get('quantidade_maxima_participantes') < 5:
            raise serializers.ValidationError({"quantidade_maxima_participantes": "A quantidade máxima de participantes deve ser no mínimo 5."})

        # FN001: Critério: Se o evento for gratuito, o preço do ingresso deve ser 0.00.
        is_gratuito = data.get('is_gratuito', True) # Padrão True
        preco = data.get('preco_ingresso', 0.00)    # Padrão 0.00
        
        if is_gratuito and preco != 0.00:
            # Corrige ou força a validação. Neste caso, forçamos a validação:
            raise serializers.ValidationError({"preco_ingresso": "Se o ingresso for gratuito, o preço deve ser 0.00."})
        if not is_gratuito and preco <= 0.00:
            raise serializers.ValidationError({"preco_ingresso": "Para eventos pagos, o preço deve ser maior que 0.00."})

        # FN001: Critério: O resumo, se não enviado, deve ter um valor padrão de: “Sem detalhes especificados”
        # Isso é tratado diretamente no atributo `default` do modelo, mas pode ser forçado aqui:
        if not data.get('resumo', '').strip():
            data['resumo'] = "Sem detalhes especificados"

        # FN001: Critério: O evento deve iniciar com visibilidade habilitada (Tratado pelo `default=True` no Model)
        data['visibilidade_habilitada'] = True
        
        return data

    # ----------------------------------------
    # Lógica de criação (Handle aninhado)
    # ----------------------------------------
    def create(self, validated_data):
        # Extrai os dados de localização
        localizacao_data = validated_data.pop('localizacao') 
        
        # Cria a instância de Localizacao e salva
        localizacao = Localizacao.objects.create(**localizacao_data)
        
        # Cria a instância de Evento, passando a localização recém-criada
        evento = Evento.objects.create(localizacao=localizacao, **validated_data)
        
        return evento