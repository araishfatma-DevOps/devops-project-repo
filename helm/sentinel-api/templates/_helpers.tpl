{{- define "sentinel-api.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- define "sentinel-api.fullname" -}}
{{- if .Values.fullnameOverride }}{{ .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}{{- else }}{{ printf "%s-%s" .Release.Name (include "sentinel-api.name" .) | trunc 63 | trimSuffix "-" }}{{- end }}
{{- end }}
{{- define "sentinel-api.labels" -}}
app.kubernetes.io/name: {{ include "sentinel-api.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}
{{- define "sentinel-api.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}{{ default (include "sentinel-api.fullname" .) .Values.serviceAccount.name }}{{- else }}{{ default "default" .Values.serviceAccount.name }}{{- end }}
{{- end }}
