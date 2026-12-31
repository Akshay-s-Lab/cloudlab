resource "talos_machine_secrets" "cluster" {
  talos_version = local.cluster_versions.talos
}

data "talos_machine_configuration" "control_plane" {
  cluster_name       = var.cluster_name
  machine_type       = "controlplane"
  cluster_endpoint   = "https://${local.bootstrap_ip}:6443"
  machine_secrets    = talos_machine_secrets.cluster.machine_secrets
  talos_version      = local.cluster_versions.talos
  kubernetes_version = local.cluster_versions.kubernetes

  config_patches = [
    yamlencode({
      machine = {
        certSANs = local.cluster_api_addresses
        kernel = {
          modules = [
            { name = "binfmt_misc" },
          ]
        }
        sysctls = {
          "net.ipv4.ip_forward"             = "1"
          "net.ipv4.tcp_congestion_control" = "bbr"
          "net.ipv4.tcp_wmem"               = "4096 65536 33554432"
          "net.ipv6.conf.all.forwarding"    = "1"
        }
        time = {
          servers = ["169.254.169.254"]
        }
      }
      cluster = {
        etcd = {
          advertisedSubnets = [var.tenancy_1_vcn_cidr, module.tenancy_1_vcn.ipv6_cidr_block, var.tenancy_2_vcn_cidr, module.tenancy_2_vcn.ipv6_cidr_block]
          extraArgs         = { listen-metrics-urls = "http://0.0.0.0:2381" }
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeletConfig"
      extraArgs  = { rotate-server-certificates = "true" }
      config = {
        evictionHard = {
          "imagefs.available"  = "15%"
          "imagefs.inodesFree" = "5%"
          "memory.available"   = "1Gi"
          "nodefs.available"   = "10%"
          "nodefs.inodesFree"  = "5%"
        }
        imageMaximumGCAge = "168h"
        kubeReserved = {
          memory = "512Mi"
        }
        shutdownGracePeriod             = "0s"
        shutdownGracePeriodCriticalPods = "0s"
        shutdownGracePeriodByPodPriority = [
          { priority = 0, shutdownGracePeriodSeconds = 120 },
          { priority = 1000000000, shutdownGracePeriodSeconds = 30 },
          { priority = 2000000000, shutdownGracePeriodSeconds = 20 },
          { priority = 2000001000, shutdownGracePeriodSeconds = 20 },
        ]
        systemReserved = {
          cpu                 = "50m"
          "ephemeral-storage" = "256Mi"
          memory              = "1Gi"
          pid                 = "100"
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeNodeConfig"
      labels = {
        "node.longhorn.io/create-default-disk"                    = "true"
        "oci.oraclecloud.com/ip-family-ipv6"                      = "true"
        "topology.cloudlab.io/location"                           = "oci"
        "node.kubernetes.io/exclude-from-external-load-balancers" = { "$patch" = "delete" }
      }
      taints = {
        "node-role.kubernetes.io/control-plane" = { "$patch" = "delete" }
      }
      nodeIP = {
        validSubnets = [var.tenancy_1_vcn_cidr, module.tenancy_1_vcn.ipv6_cidr_block, var.tenancy_2_vcn_cidr, module.tenancy_2_vcn.ipv6_cidr_block]
      }
    }),
    yamlencode({
      apiVersion     = "v1alpha1"
      kind           = "KubeNetworkConfig"
      podSubnets     = var.kubernetes_pod_subnets
      serviceSubnets = var.kubernetes_service_subnets
    }),
    yamlencode({
      apiVersion    = "v1alpha1"
      kind          = "KubeAPIServerConfig"
      certExtraSANs = local.cluster_api_addresses
      env           = { GOMEMLIMIT = "1GiB" }
      resources     = { requests = { cpu = "100m", memory = "1Gi" } }
    }),
    yamlencode({
      apiVersion                  = "v1alpha1"
      kind                        = "KubeTalosAPIAccessConfig"
      allowedRoles                = ["os:etcd:backup"]
      allowedKubernetesNamespaces = ["talos-backup"]
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeControllerManagerConfig"
      extraArgs  = { bind-address = "0.0.0.0", terminated-pod-gc-threshold = "1" }
      resources  = { requests = { cpu = "10m", memory = "96Mi" } }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeSchedulerConfig"
      extraArgs  = { bind-address = "0.0.0.0" }
      resources  = { requests = { cpu = "5m", memory = "64Mi" } }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeProxyConfig"
      config     = { metricsBindAddress = "0.0.0.0:10249" }
      resources  = { requests = { cpu = "5m", memory = "48Mi" } }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeFlannelCNIConfig"
      resources  = { requests = { cpu = "5m", memory = "32Mi" } }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UserVolumeConfig"
      name       = "local-path-provisioner"
      volumeType = "directory"
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UserVolumeConfig"
      name       = "longhorn"
      volumeType = "directory"
      mount      = { secure = false }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "ExtensionServiceConfig"
      name       = "tailscale"
      environment = [
        "TS_AUTHKEY=${var.tailscale_client_secret}?preauthorized=true&ephemeral=false",
        "TS_EXTRA_ARGS=--advertise-tags=tag:k8s-cloudlab",
        "TS_ACCEPT_DNS=false",
      ]
    }),
  ]
}

data "talos_machine_configuration" "worker" {
  cluster_name       = var.cluster_name
  machine_type       = "worker"
  cluster_endpoint   = "https://${local.bootstrap_ip}:6443"
  machine_secrets    = talos_machine_secrets.cluster.machine_secrets
  talos_version      = local.cluster_versions.talos
  kubernetes_version = local.cluster_versions.kubernetes

  config_patches = [
    yamlencode({
      machine = {
        certSANs = local.cluster_api_addresses
        kernel = {
          modules = [
            { name = "binfmt_misc" },
          ]
        }
        sysctls = {
          "net.ipv4.ip_forward"             = "1"
          "net.ipv4.tcp_congestion_control" = "bbr"
          "net.ipv4.tcp_wmem"               = "4096 65536 33554432"
          "net.ipv6.conf.all.forwarding"    = "1"
        }
        time = {
          servers = ["169.254.169.254"]
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeletConfig"
      extraArgs  = { rotate-server-certificates = "true" }
      config = {
        evictionHard = {
          "imagefs.available"  = "15%"
          "imagefs.inodesFree" = "5%"
          "memory.available"   = "1Gi"
          "nodefs.available"   = "10%"
          "nodefs.inodesFree"  = "5%"
        }
        imageMaximumGCAge = "168h"
        kubeReserved = {
          memory = "512Mi"
        }
        shutdownGracePeriod             = "0s"
        shutdownGracePeriodCriticalPods = "0s"
        shutdownGracePeriodByPodPriority = [
          { priority = 0, shutdownGracePeriodSeconds = 120 },
          { priority = 1000000000, shutdownGracePeriodSeconds = 30 },
          { priority = 2000000000, shutdownGracePeriodSeconds = 20 },
          { priority = 2000001000, shutdownGracePeriodSeconds = 20 },
        ]
        systemReserved = {
          cpu                 = "50m"
          "ephemeral-storage" = "256Mi"
          memory              = "1Gi"
          pid                 = "100"
        }
      }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "KubeNodeConfig"
      labels = {
        "node.longhorn.io/create-default-disk" = "true"
        "oci.oraclecloud.com/ip-family-ipv6"   = "true"
        "topology.cloudlab.io/location"        = "oci"
      }
      nodeIP = {
        validSubnets = [var.tenancy_1_vcn_cidr, module.tenancy_1_vcn.ipv6_cidr_block, var.tenancy_2_vcn_cidr, module.tenancy_2_vcn.ipv6_cidr_block]
      }
    }),
    yamlencode({
      apiVersion     = "v1alpha1"
      kind           = "KubeNetworkConfig"
      podSubnets     = var.kubernetes_pod_subnets
      serviceSubnets = var.kubernetes_service_subnets
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UserVolumeConfig"
      name       = "local-path-provisioner"
      volumeType = "directory"
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UserVolumeConfig"
      name       = "longhorn"
      volumeType = "directory"
      mount      = { secure = false }
    }),
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "ExtensionServiceConfig"
      name       = "tailscale"
      environment = [
        "TS_AUTHKEY=${var.tailscale_client_secret}?preauthorized=true&ephemeral=false",
        "TS_EXTRA_ARGS=--advertise-tags=tag:k8s-cloudlab",
        "TS_ACCEPT_DNS=false",
      ]
    }),
  ]
}
