function tienda --description "Chat con el modelo entrenado de la tienda"
    curl -s http://127.0.0.1:11434/api/generate -d "{\"model\":\"tienda-kz\",\"prompt\":\"$argv\",\"stream\":false,\"think\":false,\"options\":{\"num_predict\":120}}" | jq -r .response
end
