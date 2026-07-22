import time
from django.http import HttpResponse
from rest_framework.decorators import api_view
from rest_framework.response import Response
from .welcome import WELCOME_HTML

_start = time.time()


def home(request):
    return HttpResponse(WELCOME_HTML, content_type='text/html')


@api_view(['GET'])
def health(request):
    return Response({'status': 'ok', 'uptime': round(time.time() - _start, 1)})


@api_view(['GET'])
def api_info(request):
    import os
    return Response({
        'app': 'python-ec2-app',
        'version': '1.0.0',
        'env': os.environ.get('APP_ENV', 'development'),
    })
