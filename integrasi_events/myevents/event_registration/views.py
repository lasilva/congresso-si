from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Evento, Localizacao
from .serializers import EventoSerializer
from django.shortcuts import get_object_or_404
from django.http import HttpResponse
from django.conf import settings
from rest_framework.parsers import MultiPartParser, FormParser
from django.core.files.storage import FileSystemStorage
import os

# ----------------------------------
# 4. Endpoint REST para Cadastro
# ----------------------------------

class EventoViewSet(viewsets.ModelViewSet):
    """ ViewSet para operações CRUD no modelo Evento. """
    queryset = Evento.objects.all()
    serializer_class = EventoSerializer

    # ----------------------------------------------------
    # Rota: POST /api/v1/eventos/cadastro/
    # (Custom action para maior clareza e retorno 201)
    # ----------------------------------------------------
    @action(detail=False, methods=['post'], url_path='cadastro')
    def cadastrar_evento(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        self.perform_create(serializer)
        
        # Critério: O resultado da criação deve retornar o status 201
        return Response(serializer.data, status=status.HTTP_201_CREATED)

    # ----------------------------------------------------
    # 5. Endpoint para Upload da Imagem
    # Rota: POST /api/v1/eventos/{pk}/upload_logotipo/
    # ----------------------------------------------------
    @action(detail=True, methods=['post'], parser_classes=[MultiPartParser, FormParser], url_path='upload_logotipo')
    def upload_logotipo(self, request, pk=None):
        evento = get_object_or_404(Evento, pk=pk)
        
        if 'logotipo' not in request.data:
            return Response({"logotipo": "É necessário enviar um arquivo de imagem 'logotipo'."}, status=status.HTTP_400_BAD_REQUEST)

        uploaded_file = request.data['logotipo']
        
        # Configuração de armazenamento (certifique-se de que MEDIA_ROOT está configurado no settings.py)
        # Ex: MEDIA_ROOT = BASE_DIR / 'media' e MEDIA_URL = '/media/'
        fs = FileSystemStorage(location=os.path.join(settings.MEDIA_ROOT, 'event_logos'))
        
        # Salva o arquivo na pasta 'event_logos'
        filename = fs.save(uploaded_file.name, uploaded_file)
        file_url = os.path.join('event_logos', filename)
        
        # Atualiza a URL do logotipo no modelo Evento
        evento.logotipo_url = file_url
        evento.save()
        
        return Response({'message': 'Logotipo enviado com sucesso.', 'logotipo_url': file_url}, status=status.HTTP_200_OK)

    # ----------------------------------------------------
    # 6. Endpoint GET para recuperar um evento pelo código
    # Rota: GET /api/v1/eventos/{pk}/
    # (Este é o comportamento padrão do ModelViewSet, 
    # mas o nome da função é `retrieve`)
    # ----------------------------------------------------
    def retrieve(self, request, pk=None):
        # A função get_object_or_404 é utilizada internamente pelo DRF
        evento = get_object_or_404(self.get_queryset(), pk=pk)
        serializer = self.get_serializer(evento)
        return Response(serializer.data)


# ----------------------------------------------------
# 7. Endpoint para recuperar a imagem cadastrada
# (É um endpoint de arquivos estáticos/media, não um REST endpoint)
# ----------------------------------------------------
# O Django/DRF não serve arquivos de mídia diretamente em produção. 
# Em desenvolvimento, isso é feito configurando o `urls.py` principal.
# (Veja abaixo a seção de URLs)


def detail(request):
    return HttpResponse("You're looking at question %s.")