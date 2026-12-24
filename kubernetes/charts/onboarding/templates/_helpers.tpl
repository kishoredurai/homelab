{{- define "onboarding.labels" -}}
app.kubernetes.io/managed-by: argocd
homelab/app: {{ required "name is required" .Values.name }}
{{- end -}}
