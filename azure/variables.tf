variable "aks_api_server_authorized_ip_ranges" {
  description = "List of CIDR ranges allowed to reach the AKS API server. Leave empty to allow Azure defaults."
  type        = list(string)
  default     = []
}

variable "aks_min_nodes" {
  description = "Minimum number of AKS worker nodes (sizes the fixed system node pool's node_count). If null, chosen by size_profile."
  type        = number
  default     = null
}

variable "aks_node_cpu_limit" {
  description = "Total vCPU ceiling for Karpenter/NAP-provisioned workload nodes, applied as the general NodePool's spec.limits.cpu. NAP stops provisioning once exceeded. If null, chosen by size_profile."
  type        = number
  default     = null
}

variable "aks_node_cpu_max" {
  description = "Per-node vCPU cap for Karpenter/NAP-provisioned workload nodes, applied as the general NodePool's karpenter.azure.com/sku-cpu Lt requirement. Bounds the size of any single workload node within the D family. If null, chosen by size_profile."
  type        = number
  default     = null
}

variable "aks_version" {
  description = "Version of AKS to deploy."
  type        = string
  default     = "1.37"
}

variable "auth_hostname" {
  description = "Hostname for the default GoodData identity provider (Dex) ingress."
  type        = string
  validation {
    condition     = length(trimspace(var.auth_hostname)) > 0
    error_message = "auth_hostname must be provided."
  }
}

variable "azure_additional_tags" {
  description = "Map of additional tags to apply to all Azure resources"
  type        = map(string)
  default     = {}
}

variable "azure_dns_zone_name" {
  description = "Name of the existing Azure DNS public zone used by external-dns when dns_provider = \"azure-dns\" (e.g. \"example.com\"). The zone must already exist in your subscription."
  type        = string
  default     = ""
  validation {
    condition     = var.dns_provider != "azure-dns" || length(trimspace(var.azure_dns_zone_name)) > 0
    error_message = "azure_dns_zone_name is required when dns_provider is \"azure-dns\"."
  }
}

variable "azure_dns_zone_resource_group_name" {
  description = "Name of the resource group that contains the Azure DNS zone referenced by azure_dns_zone_name. Required when dns_provider = \"azure-dns\"."
  type        = string
  default     = ""
  validation {
    condition     = var.dns_provider != "azure-dns" || length(trimspace(var.azure_dns_zone_resource_group_name)) > 0
    error_message = "azure_dns_zone_resource_group_name is required when dns_provider is \"azure-dns\"."
  }
}

variable "azure_location" {
  description = "Azure location to deploy resources to."
  type        = string
  default     = "East US"
}

variable "azure_storage_class" {
  description = "Kubernetes StorageClass for GoodData.CN chart PVCs. If null, chosen by size_profile (standard for dev, premium for prod)."
  type        = string
  default     = null
}

variable "azure_subscription_id" {
  description = "Azure subscription ID to deploy resources to. If not set, uses current az login subscription."
  type        = string
  default     = null
}

variable "azure_tenant_id" {
  description = "Azure tenant ID for authentication. If not set, uses current az login tenant."
  type        = string
  default     = null
}

variable "deployment_name" {
  description = "Name prefix for all Azure resources."
  type        = string
  default     = "gooddata-cn"

  validation {
    condition     = can(regex("^[a-z0-9-]{1,50}$", var.deployment_name)) && length(join("", regexall("[0-9a-z]", lower(var.deployment_name)))) <= 18
    error_message = "The deployment_name must contain only lowercase letters, numbers, and hyphens. After removing non-alphanumeric characters, it must be ≤18 characters to allow space for 6-character random suffix."
  }
}

variable "dns_provider" {
  description = "DNS management mode on Azure. \"self-managed\" leaves DNS to the user; \"azure-dns\" deploys external-dns wired to an existing Azure DNS zone and automatically maintains A records for each GoodData hostname."
  type        = string
  default     = "self-managed"
  validation {
    condition     = contains(["self-managed", "azure-dns"], var.dns_provider)
    error_message = "dns_provider must be \"self-managed\" or \"azure-dns\"."
  }
}

variable "dockerhub_access_token" {
  description = "Docker Hub access token (can be created in Settings > Personal Access Tokens)"
  type        = string
  default     = ""
  sensitive   = true
  validation {
    condition     = var.enable_image_cache ? length(var.dockerhub_access_token) > 0 : true
    error_message = "dockerhub_access_token must be provided when enable_image_cache is true."
  }
}

variable "dockerhub_username" {
  description = "Docker Hub username (used to pull images without hitting rate limits). Free account is enough."
  type        = string
  default     = ""
  sensitive   = true
  validation {
    condition     = var.enable_image_cache ? length(var.dockerhub_username) > 0 : true
    error_message = "dockerhub_username must be provided when enable_image_cache is true."
  }
}

variable "enable_ai_features" {
  description = "Enable AI features in the gooddata-cn chart (GenAI service, semantic search, chat, metadata sync, and Qdrant)."
  type        = bool
  default     = true
}

variable "enable_gdcn_autoscaling" {
  description = "Enable KEDA-based horizontal autoscaling for the GoodData.CN UI and core services."
  type        = bool
  default     = false

  validation {
    condition = !var.enable_gdcn_autoscaling || try(
      tonumber(split(".", var.helm_gdcn_version)[0]) > 4 ||
      (tonumber(split(".", var.helm_gdcn_version)[0]) == 4 && tonumber(split(".", var.helm_gdcn_version)[1]) >= 12),
    false)
    error_message = "Autoscaling requires helm_gdcn_version >= 4.12.0. Upgrade the chart, or set enable_gdcn_autoscaling = false."
  }
}

variable "enable_experimental_features" {
  description = "Enable experimental AI features in the gooddata-cn chart. These are subject to change and the set of features may evolve over time."
  type        = bool
  default     = false
}

variable "enable_image_cache" {
  description = "Enable image caching (ACR pull-through cache). If false, images are pulled from upstream registries directly."
  type        = bool
  default     = false
}

variable "enable_llm_observability" {
  description = "Enable self-hosted Langfuse LLM observability and wire the GoodData.CN gen-ai services to it"
  type        = bool
  default     = false

  validation {
    condition     = var.enable_llm_observability ? var.enable_ai_features : true
    error_message = "enable_llm_observability requires enable_ai_features = true; the gen-ai services are what emit the traces."
  }
}

variable "enable_observability" {
  description = "Enable observability stack (Prometheus, Loki, Tempo, Grafana)"
  type        = bool
  default     = false
}

variable "gdcn_helm_extra_values" {
  description = "Additional Helm values YAML string appended to the gooddata-cn chart values. Use to override sub-chart settings not exposed as Terraform variables."
  type        = string
  default     = ""
}

variable "gdcn_license_key" {
  description = "GoodData.CN license key (provided by your GoodData contact)"
  type        = string
  sensitive   = true
}

variable "gdcn_namespace" {
  description = "Kubernetes namespace used for GoodData.CN resources (and service account)."
  type        = string
  default     = "gooddata-cn"
  validation {
    condition     = length(trimspace(var.gdcn_namespace)) > 0
    error_message = "gdcn_namespace must be provided."
  }
}

variable "gdcn_orgs" {
  description = "Organizations to manage as Organization custom resources. If empty, Terraform does not create any Organization objects."
  type = list(object({
    admin_group = string
    admin_user  = string
    hostname    = string
    id          = string
    name        = string
  }))
  default = []

  validation {
    condition = (
      length(distinct([for org in var.gdcn_orgs : trimspace(org.id)])) == length(var.gdcn_orgs) &&
      length(distinct([for org in var.gdcn_orgs : trimspace(org.hostname)])) == length(var.gdcn_orgs)
      ) && alltrue([
        for org in var.gdcn_orgs : (
          length(trimspace(org.id)) > 0 &&
          can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", trimspace(org.id))) &&
          length(trimspace(org.name)) > 0 &&
          length(trimspace(org.admin_user)) > 0 &&
          length(trimspace(org.admin_group)) > 0 &&
          length(trimspace(org.hostname)) > 0
        )
    ])
    error_message = "gdcn_orgs must have unique non-empty ids (lowercase DNS labels) and hostnames, and each org must set non-empty name, admin_user, admin_group, and hostname."
  }
}

variable "geo_basemap_provider" {
  description = "Basemap provider backing geo charts: \"none\" disables them, \"mapbox\" uses Mapbox with geo_mapbox_token."
  type        = string
  default     = "none"

  validation {
    condition     = contains(["none", "mapbox"], var.geo_basemap_provider)
    error_message = "geo_basemap_provider must be one of: none, mapbox."
  }
}

variable "geo_mapbox_token" {
  description = "Mapbox access token. Required when geo_basemap_provider is \"mapbox\"."
  type        = string
  sensitive   = true
  default     = ""

  validation {
    condition     = var.geo_basemap_provider != "mapbox" || trimspace(var.geo_mapbox_token) != ""
    error_message = "geo_mapbox_token must be set when geo_basemap_provider is \"mapbox\"."
  }
}

variable "helm_cert_manager_version" {
  description = "Version of the cert-manager Helm chart to deploy. https://artifacthub.io/packages/helm/cert-manager/cert-manager"
  type        = string
  # renovate: depName=cert-manager registryUrl=https://charts.jetstack.io
  default = "v1.21.3"
}

variable "helm_clickhouse_operator_version" {
  description = "Version of the clickhouse-operator-helm Helm chart to deploy. https://github.com/ClickHouse/clickhouse-operator"
  type        = string
  # renovate: datasource=docker depName=clickhouse-operator-helm packageName=ghcr.io/clickhouse/clickhouse-operator-helm
  default = "0.0.8"
}

variable "helm_external_dns_version" {
  description = "Version of the external-dns Helm chart to deploy. https://artifacthub.io/packages/helm/external-dns/external-dns"
  type        = string
  # renovate: depName=external-dns registryUrl=https://kubernetes-sigs.github.io/external-dns/
  default = "1.24.0"
}

variable "helm_gdcn_version" {
  description = "Version of the gooddata-cn Helm chart to deploy. https://artifacthub.io/packages/helm/gooddata-cn/gooddata-cn"
  type        = string

  validation {
    # A version carrying semver build metadata (1.2.3+abc) is a pre-release chart
    # that the release-number floor below cannot be checked against.
    condition = (
      var.ingress_controller != "istio_gateway" || strcontains(var.helm_gdcn_version, "+") ? true : (
        length(split(".", var.helm_gdcn_version)) >= 2 &&
        can(tonumber(split(".", var.helm_gdcn_version)[0])) &&
        can(tonumber(split(".", var.helm_gdcn_version)[1])) &&
        (
          tonumber(split(".", var.helm_gdcn_version)[0]) > 3 ||
          (
            tonumber(split(".", var.helm_gdcn_version)[0]) == 3 &&
            tonumber(split(".", var.helm_gdcn_version)[1]) >= 53
          )
        )
      )
    )
    error_message = "ingress_controller=\"istio_gateway\" requires helm_gdcn_version >= 3.53.0."
  }
}

variable "helm_grafana_version" {
  description = "Version of the grafana Helm chart to deploy. https://artifacthub.io/packages/helm/grafana/grafana"
  type        = string
  # renovate: depName=grafana registryUrl=https://grafana.github.io/helm-charts
  default = "10.5.15"
}

variable "helm_istio_version" {
  description = "Version of the Istio Helm charts (base, istiod, gateway). https://istio.io/latest/docs/setup/install/helm/"
  type        = string
  # renovate: depName=base registryUrl=https://istio-release.storage.googleapis.com/charts
  default = "1.30.8"
}

variable "helm_langfuse_version" {
  description = "Version of the langfuse Helm chart to deploy. https://artifacthub.io/packages/helm/langfuse/langfuse"
  type        = string
  # renovate: depName=langfuse registryUrl=https://langfuse.github.io/langfuse-k8s
  default = "2.2.6"
}

variable "helm_loki_version" {
  description = "Version of the loki Helm chart to deploy (grafana-community). https://github.com/grafana-community/helm-charts/tree/main/charts/loki"
  type        = string
  # renovate: depName=loki registryUrl=https://grafana-community.github.io/helm-charts
  default = "21.5.0"
}

variable "helm_kube_prometheus_stack_version" {
  description = "Version of the kube-prometheus-stack Helm chart to deploy. https://artifacthub.io/packages/helm/prometheus-community/kube-prometheus-stack"
  type        = string
  # renovate: depName=kube-prometheus-stack registryUrl=https://prometheus-community.github.io/helm-charts
  default = "93.11.1"
}

variable "helm_promtail_version" {
  description = "Version of the promtail Helm chart to deploy. https://artifacthub.io/packages/helm/grafana/promtail"
  type        = string
  # renovate: depName=promtail registryUrl=https://grafana.github.io/helm-charts
  default = "6.17.1"
}

variable "helm_pulsar_version" {
  description = "Version of the pulsar Helm chart to deploy. https://artifacthub.io/packages/helm/apache/pulsar"
  type        = string
  # renovate: depName=pulsar registryUrl=https://pulsar.apache.org/charts
  default = "4.8.0"
}

variable "helm_tempo_version" {
  description = "Version of the tempo Helm chart to deploy. https://artifacthub.io/packages/helm/grafana/tempo"
  type        = string
  # renovate: depName=tempo registryUrl=https://grafana.github.io/helm-charts
  default = "1.24.4"
}

variable "helm_traefik_version" {
  description = "Version of the Traefik Helm chart to deploy. https://artifacthub.io/packages/helm/traefik/traefik"
  type        = string
  # renovate: depName=traefik registryUrl=https://traefik.github.io/charts
  default = "42.4.1"
}

variable "ingress_behind_l7" {
  description = "Whether the ingress controller is running behind an L7 proxy/load balancer (enables trusting X-Forwarded-* headers)."
  type        = bool
  default     = false
}

# GoodData internal use only: install an unreleased build instead of the public
# chart. See "Installing an internal build" in the README.
variable "internal_chart_repository" {
  description = "Chart repository for gooddata-cn. Leave at the default unless installing an internal build."
  type        = string
  default     = "https://charts.gooddata.com/"
}

variable "internal_registry_aws_profile" {
  description = "AWS CLI profile used to mint an ECR token when internal_registry_server is an ECR host. Empty uses the default credential chain."
  type        = string
  default     = ""
}

variable "internal_registry_password" {
  description = "Password for internal_registry_server. Required for a non-ECR host; an ECR host mints its own token."
  type        = string
  sensitive   = true
  default     = ""
}

variable "internal_registry_server" {
  description = "Registry holding an internal build's chart and images. Also authenticates internal_chart_repository when the chart lives on the same host. Empty uses the public chart and images."
  type        = string
  default     = ""
}

variable "internal_registry_username" {
  description = "Username for internal_registry_server. Required for a non-ECR host; an ECR host mints its own token."
  type        = string
  default     = ""
}

variable "langfuse_admin_email" {
  description = "Email of the bootstrap Langfuse admin."
  type        = string
  default     = ""

  validation {
    condition     = var.enable_llm_observability ? length(trimspace(var.langfuse_admin_email)) > 0 : true
    error_message = "langfuse_admin_email must be provided when enable_llm_observability is true."
  }
}

variable "langfuse_tracing_environment" {
  description = "Langfuse tracing environment reported by the GoodData.CN gen-ai services. Empty keeps the chart default."
  type        = string
  default     = "dev"
}

variable "ingress_controller" {
  description = "Ingress controller to deploy. Use traefik for Kubernetes Ingress via Traefik, or istio_gateway to expose the Istio ingress gateway via LoadBalancer."
  type        = string
  default     = "traefik"

  validation {
    condition     = contains(["traefik", "istio_gateway"], var.ingress_controller)
    error_message = "ingress_controller must be one of: \"traefik\", \"istio_gateway\". ingress-nginx was removed: use \"traefik\", and rename ingress_nginx_behind_l7 -> ingress_behind_l7 and helm_ingress_nginx_version -> helm_traefik_version."
  }
}

variable "letsencrypt_email" {
  description = "Email address used for Let's Encrypt ACME registration (only required when tls_mode = \"letsencrypt\")"
  type        = string
  default     = ""
  validation {
    condition     = var.tls_mode != "letsencrypt" ? true : length(trimspace(var.letsencrypt_email)) > 0
    error_message = "letsencrypt_email must be provided when tls_mode is \"letsencrypt\"."
  }
}

variable "llm_observability_hostname" {
  description = "Hostname for the Langfuse UI"
  type        = string
  default     = ""

  validation {
    condition     = var.enable_llm_observability ? length(trimspace(var.llm_observability_hostname)) > 0 : true
    error_message = "llm_observability_hostname must be provided when enable_llm_observability is true."
  }
}

variable "loki_retention_period" {
  description = "Loki log retention period (Go duration; multiple of 24h, e.g. 168h = 7 days)."
  type        = string
  default     = "168h"
}

variable "prometheus_retention_period" {
  description = "Prometheus metrics retention period (e.g. 168h = 7 days)."
  type        = string
  default     = "168h"
}

variable "tempo_retention_period" {
  description = "Tempo trace retention period (Go duration, e.g. 168h = 7 days)."
  type        = string
  default     = "168h"
}

variable "observability_hostname" {
  description = "Hostname for Grafana"
  type        = string
  default     = ""

  validation {
    condition     = var.enable_observability ? length(trimspace(var.observability_hostname)) > 0 : true
    error_message = "observability_hostname must be provided when enable_observability is true."
  }
}

variable "postgresql_backup_retention_days" {
  description = "Days of automated PostgreSQL backups / point-in-time recovery. If null, chosen by size_profile (14 for prod, 7 for dev)."
  type        = number
  default     = null
  validation {
    # coalesce keeps floor() off a null value: Terraform before 1.12
    # evaluates both sides of ||.
    condition = (
      coalesce(var.postgresql_backup_retention_days, 7) == floor(coalesce(var.postgresql_backup_retention_days, 7))
      && coalesce(var.postgresql_backup_retention_days, 7) >= 7
      && coalesce(var.postgresql_backup_retention_days, 7) <= 35
    )
    error_message = "postgresql_backup_retention_days must be a whole number of days between 7 and 35."
  }
}

variable "postgresql_geo_redundant_backup" {
  description = "Replicate PostgreSQL backups to the Azure paired region. Create-time only: changing it on an existing server destroys and recreates the database."
  type        = bool
  default     = false
}

variable "postgresql_storage_mb" {
  description = "Azure Database for PostgreSQL storage in MB. If null, chosen by size_profile. Set this if auto_grow_enabled has raised the disk above the profile value, since Azure rejects storage decreases."
  type        = number
  default     = null
}

variable "postgresql_sku_name" {
  description = "Azure Database for PostgreSQL SKU name. If null, chosen by size_profile. E.g. B_Standard_B1ms, GP_Standard_D2s_v3, MO_Standard_E4s_v3"
  type        = string
  default     = null
}


variable "size_profile" {
  description = "Sizing profile for GoodData.CN and supporting services."
  type        = string
  default     = "prod-small"
  validation {
    condition     = contains(["dev", "prod-small", "prod-large"], var.size_profile)
    error_message = "size_profile must be one of: dev, prod-small, prod-large."
  }
}

variable "tls_mode" {
  description = "TLS management mode. Use letsencrypt for Let's Encrypt certificates."
  type        = string
  default     = "letsencrypt"
  validation {
    condition     = var.tls_mode == "letsencrypt"
    error_message = "tls_mode must be \"letsencrypt\" on Azure."
  }
}
