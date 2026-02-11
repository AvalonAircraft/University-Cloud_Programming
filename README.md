# Cloud-Architektur: Hochverfuegbar, Auto-Skalierend & Global (AWS + Terraform)

Dieses Projekt deployt eine **produktionsreife Cloud-Architektur** auf AWS, die drei zentrale Anforderungen erfuellt:

| Eigenschaft | AWS-Dienst | Wie? |
|---|---|---|
| **Hochverfuegbarkeit** | VPC Multi-AZ + ALB + ECS Fargate | 2 Availability Zones, min. 2 Container-Tasks, ALB verteilt Traffic |
| **Auto-Scaling** | ECS Service Auto Scaling | Target-Tracking auf CPU-Auslastung (skaliert 2-10 Tasks) |
| **Geringe Latenz weltweit** | CloudFront CDN | 450+ Edge-Locations weltweit cachen und leiten Traffic weiter |
| **Sicherheit** | HTTPS + Security Groups + IAM | TLS-Verschluesselung, ALB nur via CloudFront erreichbar |

---

## Voraussetzungen

Du brauchst **nur 3 Dinge** - keine Domain, kein SSL-Zertifikat, kein Docker:

| Was | Wozu | Download |
|---|---|---|
| **Terraform >= 1.5** | Infrastructure-as-Code Tool | [terraform.io/downloads](https://developer.hashicorp.com/terraform/downloads) |
| **AWS CLI v2** | AWS-Zugriff ueber Terminal | [docs.aws.amazon.com](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) |
| **AWS Account** | Ziel-Account fuer das Deployment | [aws.amazon.com](https://aws.amazon.com/) |

> **Rechte:** Du brauchst `AdministratorAccess` in deinem AWS-Account (fuer Uni-Projekte am einfachsten). Alternativ mindestens: VPC, EC2, ECS, ELB, CloudFront, IAM, CloudWatch, Application Auto Scaling.

**Was du NICHT brauchst:**
- Keine eigene Domain
- Kein SSL-Zertifikat (CloudFront liefert eins automatisch)
- Kein Docker (wir nutzen das oeffentliche `nginx:latest` Image)
- Kein S3 Bucket, keine Datenbank

### Installation pruefen

```bash
terraform -version    # Muss >= 1.5 sein
aws --version         # Muss v2.x sein
```

---

## SSL/HTTPS-Zertifikat 

CloudFront stellt automatisch ein kostenloses TLS-Zertifikat fuer die generierte URL bereit (z.B. `https://d1234abcdef.cloudfront.net`). Dieses Zertifikat wird von AWS verwaltet, automatisch erneuert und ist sofort nach dem Deployment aktiv.


---

## Schritt-fuer-Schritt Deployment

### Schritt 1: AWS Credentials einrichten

```bash
aws configure
# AWS Access Key ID:     <dein-key>
# AWS Secret Access Key: <dein-secret>
# Default region:        us-east-1
# Default output format: json

# Pruefen ob es funktioniert:
aws sts get-caller-identity
```

> **Wichtig:** Du brauchst `AdministratorAccess` oder mindestens Rechte fuer VPC, ECS, ELB, CloudFront, IAM und CloudWatch.

### Schritt 2: Repository klonen

```bash
git clone <REPO_URL>
cd Terraform_Code
```

### Schritt 3: Terraform initialisieren

```bash
terraform -chdir=stacks/main init
```

Erwartete Ausgabe:
```
Initializing modules...
Initializing provider plugins...
Terraform has been successfully initialized!
```

### Schritt 4: Deployment planen (Vorschau)

```bash
terraform -chdir=stacks/main plan
```

Dieser Befehl zeigt dir **alle Ressourcen die erstellt werden**, ohne etwas zu aendern. Pruefe die Ausgabe.

Erwartete Ressourcen (~20 Stueck):
- 1 VPC + 1 Internet Gateway
- 2 Public Subnets + 2 Private Subnets
- 1 NAT Gateway + 1 Elastic IP
- Route Tables + Associations
- 2 Security Groups + 4 Regeln
- 1 ALB + 1 Target Group + 1 Listener
- 1 ECS Cluster + 1 Task Definition + 1 Service
- 2 IAM Roles + 1 Policy Attachment
- 1 Auto Scaling Target + 1 Scaling Policy
- 1 CloudFront Distribution
- 1 CloudWatch Log Group

### Schritt 5: Deployen

```bash
terraform -chdir=stacks/main apply
```

Terraform fragt: `Do you want to perform these actions?` - Tippe **yes** und Enter.

> **Dauer:** Ca. 3-5 Minuten (CloudFront braucht am laengsten).

### Schritt 6: Ergebnisse ansehen

```bash
terraform -chdir=stacks/main output
```

Ausgabe (Beispiel):
```
cloudfront_url             = "https://d1234abcdef.cloudfront.net"
alb_dns_name               = "cloud-ha-alb-123456789.us-east-1.elb.amazonaws.com"
cloudfront_distribution_id = "E1234ABCDEF"
ecs_cluster_arn            = "arn:aws:ecs:us-east-1:123456789:cluster/cloud-ha-cluster"
ecs_service_name           = "cloud-ha-service"
vpc_id                     = "vpc-0abc123def456"
```

**Teste die Anwendung (nur ueber HTTPS via CloudFront):**
```bash
curl $(terraform -chdir=stacks/main output -raw cloudfront_url)
```

> **Hinweis:** Der ALB ist NICHT direkt erreichbar - die Security Group erlaubt nur Traffic von CloudFront-IP-Ranges. Alle Nutzer muessen ueber die CloudFront-HTTPS-URL zugreifen.

---

## Anpassungen (Optional)

Du kannst alle Werte ueber eine `terraform.tfvars` Datei anpassen:

```bash
cat > stacks/main/terraform.tfvars <<'EOF'
# Region aendern
region = "eu-central-1"

# Projektname (beeinflusst alle Ressourcen-Namen)
project_name = "mein-projekt"

# Eigenes Container-Image verwenden
container_image = "nginx:latest"
container_port  = 80

# Fargate Groesse anpassen
cpu    = 512    # 0.5 vCPU
memory = 1024   # 1 GB RAM

# Auto Scaling Grenzen
desired_count    = 2    # Start-Anzahl
min_capacity     = 2    # Minimum (Hochverfuegbarkeit)
max_capacity     = 10   # Maximum bei Last
cpu_target_value = 70   # Skaliert bei 70% CPU

# Tags
tags = {
  Project     = "MeinProjekt"
  Environment = "Production"
  ManagedBy   = "Terraform"
}
EOF
```

Danach erneut deployen:
```bash
terraform -chdir=stacks/main plan    # Aenderungen pruefen
terraform -chdir=stacks/main apply   # Anwenden
```

---

## Aufraumen / Destroy

> **WARNUNG:** Dieser Befehl loescht ALLE erstellten AWS-Ressourcen unwiderruflich!

```bash
terraform -chdir=stacks/main destroy
```

Terraform fragt: `Do you really want to destroy all resources?` - Tippe **yes** und Enter.

> **Dauer:** Ca. 3-5 Minuten.

---

## Kosten-Hinweis

| Ressource | Geschaetzte Kosten (us-east-1) | Anmerkung |
|---|---|---|
| NAT Gateway | ~$0.045/Stunde + $0.045/GB Daten | Fester Stundenpreis + Datentransfer |
| ALB | ~$0.0225/Stunde + LCU-Kosten | LCU haengt von Verbindungen/Traffic ab |
| ECS Fargate (2x 0.25 vCPU, 0.5 GB) | ~$0.02/Stunde | Pro Task: $0.01012/Stunde (CPU) + $0.00111/Stunde (Memory) |
| CloudFront | Nur Traffic-Kosten | Free Tier: 1 TB/Monat + 10 Mio. Requests |
| CloudWatch Logs | ~$0.50/GB ingested | Free Tier: 5 GB/Monat. Retention: 7 Tage |
| Auto Scaling | **Kostenlos** | Keine zusaetzlichen Kosten - der Dienst selbst ist gratis |
| IAM Roles | **Kostenlos** | IAM ist immer kostenlos (keine Gebuehren fuer Rollen/Policies) |
| Security Groups | **Kostenlos** | Keine Kosten - Teil des VPC-Dienstes |
| Elastic IP | **Kostenlos** (solange zugewiesen) | Wird vom NAT Gateway genutzt, keine Extrakosten |
| VPC + Subnets + IGW + Route Tables | **Kostenlos** | VPC-Grundressourcen haben keine Kosten |
| **Gesamt (idle, 2 Tasks)** | **~$3-4/Tag** | Bei Skalierung auf 10 Tasks: ~$5-6/Tag |

> **Tipp:** Nach dem Testen sofort `terraform destroy` ausfuehren, um Kosten zu vermeiden!
>
> **Wichtig:** Die groessten Kostentreiber sind **NAT Gateway** (~$1.08/Tag) und **ALB** (~$0.54/Tag). ECS Fargate-Kosten steigen nur, wenn Auto Scaling bei hoher Last mehr Tasks startet.

---

## Wie die 4 Eigenschaften umgesetzt werden

### 1. Hochverfuegbarkeit (High Availability)
- **VPC mit 2 Availability Zones**: Wenn eine AZ ausfaellt, laeuft die andere weiter
- **ALB verteilt Traffic**: Automatisches Health-Checking, defekte Tasks werden nicht mehr angesprochen
- **ECS Fargate min. 2 Tasks**: Immer mindestens 2 Container in verschiedenen AZs aktiv
- **Deployment Circuit Breaker**: Bei fehlerhaften Deployments automatischer Rollback

### 2. Auto-Scaling
- **ECS Service Auto Scaling** mit Target Tracking Policy
- Metrik: `ECSServiceAverageCPUUtilization`
- **Ziel:** 70% CPU-Auslastung - bei Ueberschreitung werden automatisch neue Tasks gestartet
- **Bereich:** Minimum 2, Maximum 10 Tasks
- **Scale-In:** Wenn Last sinkt, werden ueberfluessige Tasks automatisch entfernt

### 3. Geringe Latenz weltweit (Global Low-Latency)
- **CloudFront CDN** mit 450+ Edge-Locations auf allen Kontinenten
- Nutzer werden automatisch zum naechsten Edge-Location geroutet (Anycast DNS)
- **Origin:** ALB in us-east-1 als Backend
- **Ergebnis:** Statt 200ms+ Latenz aus Asien/Europa nur noch 10-50ms zum naechsten Edge

### 4. Sicherheit (HTTPS + Defense in Depth)
- **HTTPS erzwungen**: CloudFront leitet HTTP automatisch auf HTTPS um (`redirect-to-https`)
- **TLS 1.2+**: Minimum-Protokollversion `TLSv1.2_2021` - keine veralteten Protokolle
- **ALB nur via CloudFront**: Security Group erlaubt Ingress NUR von der AWS CloudFront Prefix List (`com.amazonaws.global.cloudfront.origin-facing`) - kein direkter Zugriff moeglich
- **Private Subnets**: ECS Container sind NICHT direkt aus dem Internet erreichbar
- **Security Groups (Least-Privilege)**: Container akzeptieren Traffic nur vom ALB
- **IAM Roles**: Separate Execution-Role und Task-Role nach Least-Privilege-Prinzip
- **NAT Gateway**: Container koennen ausgehend kommunizieren (Image Pull), aber nicht eingehend


