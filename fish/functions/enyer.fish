function enyer --description "Modelo entrenado con tu estilo de WhatsApp"
    curl -s http://127.0.0.1:11434/api/generate -d "{\"model\":\"enyer\",\"prompt\":\"$argv\",\"stream\":false,\"think\":false,\"options\":{\"num_predict\":80}}" | jq -r .response
end
