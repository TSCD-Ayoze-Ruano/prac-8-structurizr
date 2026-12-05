workspace "Plataforma Empresarial DDD" "Arquitectura con limites de confianza (R1)" {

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
                ventas = container "Microservicio de Ventas" "Gestiona pedidos, facturacion y KPIs de ventas" "Spring Boot + PostgreSQL (AWS RDS)"
                clientes = container "Microservicio de Clientes" "Gestiona la informacion de clientes y segmentacion" "Python Flask + DynamoDB"
                inventario = container "Microservicio de Inventario" "Control de existencias y logistica" "Node.js + MongoDB Atlas"
                datalake = container "Data Lake Empresarial" "Centraliza datos estructurados y no estructurados" "Amazon S3"
                glue = container "AWS Glue ETL" "Procesa y transforma datos hacia el Data Lake" "AWS Glue"
                redshift = container "Data Warehouse" "Consulta de datos agregados y modelados" "Amazon Redshift"
                dashboard = container "Panel Analitico" "Visualiza metricas clave de negocio" "AWS QuickSight"

                # Relaciones internas
                ventas -> glue "Envia datos transaccionales"
                clientes -> glue "Envia informacion de clientes"
                inventario -> glue "Envia datos logisticos"
                glue -> datalake "Carga datos transformados"
                datalake -> redshift "Proporciona datasets para analitica"
                dashboard -> redshift "Consulta datos agregados"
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
        systemContext system "Contexto_TrustBoundaries" {
            include *
            autolayout lr
        }

        container system "Contenedores_TrustBoundaries" {
            include *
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
            # Estilo general para los bordes de grupo
            element "Group" {
                strokeWidth 2
                border dashed
            }
            # Estilos especificos usando la etiqueta automatica Group:<nombre>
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
        }
    }
}