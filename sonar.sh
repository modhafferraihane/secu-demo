set -eo pipefail
URL=http://localhost:9000

# 1. Attendre que le serveur soit prêt
until curl -s $URL/api/system/status | grep -q '"UP"'; do sleep 5; done

# 2. Demander un jeton au serveur
JETON=$(curl -s -u admin:admin -X POST "$URL/api/user_tokens/generate?name=ci" | jq -r .token) # gitleaks:allow

# 3. Analyser le code
dotnet tool install --global dotnet-sonarscanner
export PATH="$PATH:$HOME/.dotnet/tools"
dotnet sonarscanner begin /k:secu-demo /d:sonar.host.url=$URL /d:sonar.token=$JETON /d:sonar.qualitygate.wait=true
dotnet build
dotnet sonarscanner end /d:sonar.token=$JETON

# 4. Afficher les problèmes trouvés
curl -s -u $JETON: "$URL/api/issues/search?components=secu-demo" | jq -r '.issues[] | "\(.severity) \(.component):\(.line) \(.message)"'