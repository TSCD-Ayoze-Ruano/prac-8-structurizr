workspace {

    model {
        // Personas
        user = person "Analista de Negocio"

        // Sistemas Externos
        externalERP = softwareSystem "ERP Externo" "Sistema fuente de pedidos"
        externalCRM = softwareSystem "CRM Externo" "Sistema fuente de clientes"

        // Sistema Principal y Contenedores
        system = softwareSystem "Plataforma Empresarial DDD" {
            ventas = container "Microservicio de Ventas" "Gestiona pedidos, facturación y KPIs de ventas" "Spring Boot + PostgreSQL (AWS RDS)"
            clientes = container "Microservicio de Clientes" "Gestiona la información de clientes y segmentación" "Python Flask + DynamoDB"
            inventario = container "Microservicio de Inventario" "Control de existencias y logística" "Node.js + MongoDB Atlas"
            datalake = container "Data Lake Empresarial" "Centraliza datos estructurados y no estructurados" "Amazon S3"
            glue = container "AWS Glue ETL" "Procesa y transforma datos hacia el Data Lake" "AWS Glue"
            redshift = container "Data Warehouse" "Consulta de datos agregados y modelados" "Amazon Redshift"
            dashboard = container "Panel Analítico" "Visualiza métricas clave de negocio" "AWS QuickSight"

            // Relaciones internas
            user -> dashboard "Consulta métricas empresariales"
            ventas -> glue "Envía datos transaccionales"
            clientes -> glue "Envía información de clientes"
            inventario -> glue "Envía datos logísticos"
            glue -> datalake "Carga datos transformados"
            datalake -> redshift "Proporciona datasets para analítica"
            dashboard -> redshift "Consulta datos agregados"
        }

        // Relaciones entre sistemas externos y contenedores
        externalERP -> ventas "Sincroniza pedidos"
        externalCRM -> clientes "Sincroniza clientes"
    }

    views {
        container system "Containers" {
            include *
            autolayout lr
        }

        theme default
    }

}