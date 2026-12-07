{{/*
=============================================================================
File        : charts/tasktracker/templates/_helpers.tpl
Assignment  : DSO202 Assignment 4 (chart from Assignment 3, adjusted in Task 1)
Descriptor  : Unit III 3.2 - Helm named templates
Purpose     : Named templates only - this file never renders an object.
=============================================================================
*/}}

{{/* Chart name, overridable. */}}
{{- define "tasktracker.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Fully qualified name, the prefix of every object. With release "tasktracker"
and chart "tasktracker" it is simply "tasktracker".
*/}}
{{- define "tasktracker.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 50 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 50 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 50 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "tasktracker.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Environment - fails the render with a clear message when missing. */}}
{{- define "tasktracker.environment" -}}
{{- required "global.environment is required: render with -f environments/<env>/values.yaml" .Values.global.environment }}
{{- end }}

{{/*
Selector labels: small and stable, because Deployment/StatefulSet selectors
are immutable. Usage: include "tasktracker.selectorLabels" (dict "ctx" $ "component" "backend")
*/}}
{{- define "tasktracker.selectorLabels" -}}
app.kubernetes.io/name: {{ include "tasktracker.name" .ctx }}
app.kubernetes.io/instance: {{ .ctx.Release.Name }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/* Full label set for metadata. */}}
{{- define "tasktracker.labels" -}}
helm.sh/chart: {{ include "tasktracker.chart" .ctx }}
{{ include "tasktracker.selectorLabels" . }}
app.kubernetes.io/part-of: task-tracker
app.kubernetes.io/managed-by: {{ .ctx.Release.Service }}
dso202/environment: {{ include "tasktracker.environment" .ctx }}
{{- end }}

{{- define "tasktracker.commonLabels" -}}
{{ include "tasktracker.labels" (dict "ctx" . "component" "shared") }}
{{- end }}

{{/*
Image reference (contract C1): repository and tag are both values. No tag is
written in any template, and an empty tag fails the render instead of
silently falling back to a floating default.
Usage: include "tasktracker.image" (dict "tier" "backend" "image" .Values.backend.image)
*/}}
{{- define "tasktracker.image" -}}
{{- $tag := required (printf "%s.image.tag is required (set it in environments/<env>/values.yaml)" .tier) .image.tag -}}
{{- printf "%s:%s" .image.repository ($tag | toString) }}
{{- end }}

{{/*
Extra environment variables from a values map (contract C2), sorted by name.
Usage: include "tasktracker.extraEnv" .Values.backend.env
*/}}
{{- define "tasktracker.extraEnv" -}}
{{- range $name, $value := . }}
- name: {{ $name }}
  value: {{ $value | toString | quote }}
{{- end }}
{{- end }}

{{/* Secret read by the Pods (contract C3); never rendered by this chart. */}}
{{- define "tasktracker.secretName" -}}
{{- required "auth.existingSecret is required: the chart never renders a Secret" .Values.auth.existingSecret }}
{{- end }}

{{- define "tasktracker.serviceAccountName" -}}
{{- printf "%s" (include "tasktracker.fullname" .) }}
{{- end }}
{{- define "tasktracker.configName" -}}
{{- printf "%s-config" (include "tasktracker.fullname" .) }}
{{- end }}
{{- define "tasktracker.dbName" -}}
{{- printf "%s-db" (include "tasktracker.fullname" .) }}
{{- end }}
{{- define "tasktracker.dbServiceName" -}}
{{- printf "%s-db-svc" (include "tasktracker.fullname" .) }}
{{- end }}
{{- define "tasktracker.backendName" -}}
{{- printf "%s-backend" (include "tasktracker.fullname" .) }}
{{- end }}
{{- define "tasktracker.frontendName" -}}
{{- printf "%s-frontend" (include "tasktracker.fullname" .) }}
{{- end }}

{{/* Stable DNS name of the database Pod: <statefulset>-0.<headless-svc>. */}}
{{- define "tasktracker.dbHost" -}}
{{- printf "%s-0.%s" (include "tasktracker.dbName" .) (include "tasktracker.dbServiceName" .) }}
{{- end }}
