function yo --description "Chat con tu asistente personal"
    curl -s http://127.0.0.1:11434/api/generate -d "{\"model\":\"personal\",\"prompt\":\"$argv\",\"stream\":false,\"think\":false,\"options\":{\"num_predict\":200}}" | jq -r .response
end
