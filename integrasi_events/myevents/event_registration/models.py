from django.db import models
from django.utils import timezone

# -----------------
# 3. Modelos Django
# -----------------

class Localizacao(models.Model):
    """
    Modelo para armazenar os dados de endereço do evento.
    Corresponde aos campos obrigatórios da localização no critério de aceite.
    """
    TIPO_LOGRADOURO_CHOICES = [
        ('Rua', 'Rua'),
        ('Avenida', 'Avenida'),
        ('Alameda', 'Alameda'),
        # Adicione outros tipos conforme necessário
    ]
    
    tipo_logradouro = models.CharField(max_length=50, choices=TIPO_LOGRADOURO_CHOICES)
    logradouro = models.CharField(max_length=255)
    numero = models.CharField(max_length=10) # Pode incluir "s/n"
    complemento = models.CharField(max_length=100, blank=True, null=True)
    bairro = models.CharField(max_length=100)
    cidade = models.CharField(max_length=100)
    uf = models.CharField(max_length=2) # Unidade Federativa
    
    class Meta:
        # Define o nome da tabela no MySQL
        db_table = 'localizacao' 

    def __str__(self):
        return f'{self.logradouro}, {self.numero} - {self.cidade}/{self.uf}'

class Evento(models.Model):
    """
    Modelo para armazenar os dados principais do evento.
    Mapeia a tabela principal do evento.
    """
    # Dados obrigatórios e validados
    nome = models.CharField(max_length=255) # Mínimo 3 caracteres (validado no serializer)
    data_realizacao = models.DateField() # Não pode ser no passado (validado no serializer)
    horario_inicio = models.TimeField()
    horario_fim = models.TimeField() # Deve ser +30min que o inicio (validado no serializer)
    
    # ---------------------------------------------
    # Chave estrangeira para o endereço (Obrigatório)
    # ---------------------------------------------
    localizacao = models.OneToOneField(Localizacao, on_delete=models.CASCADE) 
    
    # Detalhes
    responsavel = models.CharField(max_length=100, blank=True, null=True)
    carga_horaria_minutos = models.PositiveIntegerField(default=30) # Mínimo 30 min (validado no serializer)
    emite_certificado = models.BooleanField(default=False)
    
    # Imagem
    # Note: O upload do arquivo deve ser feito em um processo separado. 
    # Usaremos um CharField para guardar o caminho/URL do arquivo.
    logotipo_url = models.CharField(max_length=255, blank=True, null=True) 
    
    # Resumo (Com valor padrão se não enviado)
    resumo = models.TextField(default="Sem detalhes especificados") 
    
    # Participantes e Preço
    quantidade_maxima_participantes = models.PositiveIntegerField(default=5) # Mínimo 5 (validado no serializer)
    is_gratuito = models.BooleanField(default=True)
    preco_ingresso = models.DecimalField(max_digits=10, decimal_places=2, default=0.00) # Deve ser 0.00 se gratuito (validado no serializer)
    
    # Controle de visibilidade (Critério de aceite)
    visibilidade_habilitada = models.BooleanField(default=True) 
    
    # Campos de auditoria
    data_cadastro = models.DateTimeField(default=timezone.now)

    class Meta:
        # Define o nome da tabela no MySQL
        db_table = 'evento' 
        ordering = ['data_realizacao', 'horario_inicio']

    def __str__(self):
        return self.nome