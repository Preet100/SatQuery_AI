import os
import uvicorn
from backend.app import app

if __name__ == '__main__':
    host = os.getenv('HOST', '0.0.0.0')
    port = int(os.getenv('PORT', 8000))
    print(f'Starting SatQuery AI server on port {port}...')
    print(f'Open in browser: http://127.0.0.1:{port}')
    uvicorn.run(app, host=host, port=port)
