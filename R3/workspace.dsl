workspace "Plataforma Empresarial DDD" "Arquitectura completa con limites de confianza (R1), observabilidad/seguridad (R2) y vista de flujo Data Lake (R3)" {

    model {
        # Activa la renderizacion visual de los grupos como limites de confianza
        properties {
            "structurizr.groupSeparator" "/"
        }

        # --- LIMITE DE CONFIANZA 1: USUARIOS ---
        group "Limite de Confianza - Usuarios Internos" {
            user = person "Analista de Negocio" "Consulta KPIs y metricas empresariales" "Usuario"
            dataConsumer = person "Cientifico de Datos" "Explora y modela datos en el Data Lake" "Usuario"
        }

        # --- LIMITE DE CONFIANZA 2: PLATAFORMA AWS ---
        group "Limite de Confianza - Plataforma AWS (VPC Privada)" {
            system = softwareSystem "Plataforma Empresarial DDD" "Orquesta dominios de negocio, datos y analitica" {
                # Microservicios de dominio (DDD)
                ventas = container "Microservicio de Ventas" "Gestiona pedidos, facturacion y KPIs de ventas" "Spring Boot + PostgreSQL (AWS RDS)"
                clientes = container "Microservicio de Clientes" "Gestiona la informacion de clientes y segmentacion" "Python Flask + DynamoDB"
                inventario = container "Microservicio de Inventario" "Control de existencias y logistica" "Node.js + MongoDB Atlas"

                # Capa de datos y analitica
                datalake = container "Data Lake Empresarial" "Centraliza datos estructurados y no estructurados" "Amazon S3"
                glue = container "AWS Glue ETL" "Procesa y transforma datos hacia el Data Lake" "AWS Glue"
                redshift = container "Data Warehouse" "Consulta de datos agregados y modelados" "Amazon Redshift"
                dashboard = container "Panel Analitico" "Visualiza metricas clave de negocio" "AWS QuickSight"

                # Contenedores transversales de Observabilidad y Seguridad (R2)
                observability = container "Observabilidad y Logs" "Centraliza logs estructurados, metricas y alarmas" "Amazon CloudWatch" "Infraestructura"
                secrets = container "Gestion de Secretos" "Almacena y rota credenciales de BBDD y tokens de APIs" "AWS Secrets Manager" "Infraestructura"

                # Relaciones de negocio y flujo de datos
                ventas -> glue "Envia datos transaccionales"
                clientes -> glue "Envia informacion de clientes"
                inventario -> glue "Envia datos logisticos"
                glue -> datalake "Carga datos transformados"
                datalake -> redshift "Proporciona datasets para analitica"
                dashboard -> redshift "Consulta datos agregados"

                # Relaciones de Observabilidad (Logs y Metricas)
                ventas -> observability "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                clientes -> observability "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                inventario -> observability "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                glue -> observability "Registra logs de ejecucion ETL" "AWS SDK" "Observabilidad"

                # Relaciones de Seguridad (Gestion de Secretos)
                ventas -> secrets "Obtiene credenciales RDS y API ERP" "IAM / TLS" "Seguridad"
                clientes -> secrets "Obtiene credenciales API CRM" "IAM / TLS" "Seguridad"
                inventario -> secrets "Obtiene cadena de conexion MongoDB" "IAM / TLS" "Seguridad"
                glue -> secrets "Consulta credenciales de origen/destino" "IAM / TLS" "Seguridad"
            }
        }

        # --- LIMITE DE CONFIANZA 3: SISTEMAS EXTERNOS ---
        group "Limite de Confianza - Sistemas Externos (Terceros)" {
            externalERP = softwareSystem "ERP Externo" "Sistema corporativo fuente de datos de ventas" "Externo"
            externalCRM = softwareSystem "CRM Externo" "Gestion de clientes y marketing" "Externo"
        }

        # --- RELACIONES QUE CRUZAN LIMITES DE CONFIANZA ---
        # Usuarios -> Plataforma
        user -> system "Gestiona dominios empresariales"
        user -> dashboard "Consulta metricas empresariales" "HTTPS / SSO"
        dataConsumer -> system "Consulta y analiza datos en el Data Lake"
        dataConsumer -> datalake "Lee datasets crudos y curados" "IAM / S3 API"

        # Sistemas Externos <-> Plataforma
        system -> externalERP "Importa datos de ventas"
        system -> externalCRM "Sincroniza informacion de clientes"
        externalERP -> ventas "Sincroniza pedidos" "REST API / TLS"
        externalCRM -> clientes "Sincroniza clientes" "REST API / TLS"
    }

    views {
        # VISTA 1: Diagrama de Contexto con Limites de Confianza (R1)
        systemContext system "01_Contexto_TrustBoundaries" {
            include *
            autolayout lr
            description "Vista de contexto mostrando limites de confianza entre usuarios, plataforma AWS y sistemas externos."
        }

        # VISTA 2: Diagrama de Contenedores Completo (R1 + R2)
        container system "02_Contenedores_Completo" {
            include *
            autolayout lr
            description "Vista completa de contenedores incluyendo observabilidad (CloudWatch) y gestion de secretos (Secrets Manager)."
        }

        # VISTA 3 (R3): Vista Alternativa Filtrada centrada en el Flujo hacia el Data Lake
        container system "03_Flujo_Ingesta_DataLake" {
            include externalERP externalCRM ventas clientes inventario glue datalake dataConsumer
            exclude "relationship.tag==Observabilidad"
            exclude "relationship.tag==Seguridad"
            autolayout lr
            description "Vista alternativa focalizada en el pipeline de ingesta desde fuentes externas y microservicios hacia Amazon S3."
        }

        # VISTA 4 (R3 Bonus): Vista Dinamica secuencial del pipeline de datos
        dynamic system "04_Secuencia_DataLake" "Secuencia paso a paso de ingesta y consumo en el Data Lake" {
            externalERP -> ventas "1. Sincroniza pedidos"
            externalCRM -> clientes "2. Sincroniza clientes"
            ventas -> glue "3. Extrae datos transaccionales"
            clientes -> glue "4. Extrae datos de clientes"
            inventario -> glue "5. Extrae datos logisticos"
            glue -> datalake "6. Carga datasets transformados (Parquet/JSON)"
            dataConsumer -> datalake "7. Consulta y entrena modelos con los datos"
            autolayout lr
        }

        styles {
            element "Person" {
                shape person
                background #08427b
                color #ffffff
            }
            element "Software System" {
                background #1168bd
                color #ffffff
            }
            element "Externo" {
                background #999999
                color #ffffff
            }
            element "Container" {
                background #438dd5
                color #ffffff
            }
            element "Infraestructura" {
                background #37474f
                color #ffffff
            }
            element "Group" {
                strokeWidth 2
                border dashed
            }
            element "Group:Limite de Confianza - Usuarios Internos" {
                color #1b5e20
                stroke #1b5e20
            }
            element "Group:Limite de Confianza - Plataforma AWS (VPC Privada)" {
                color #0d47a1
                stroke #0d47a1
            }
            element "Group:Limite de Confianza - Sistemas Externos (Terceros)" {
                color #b71c1c
                stroke #b71c1c
            }
            relationship "Observabilidad" {
                color #607d8b
                dashed true
            }
            relationship "Seguridad" {
                color #d84315
                dashed true
            }
        }
    }
}