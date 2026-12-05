workspace {

    model {
        // Personas
        user = person "Analista de Negocio"
        dataConsumer = person "Científico de Datos"

        // Sistemas de Software
        system = softwareSystem "Plataforma Empresarial DDD" "Orquesta dominios de negocio, datos y analítica"
        externalERP = softwareSystem "ERP Externo" "Sistema corporativo fuente de datos de ventas"
        externalCRM = softwareSystem "CRM Externo" "Gestión de clientes y marketing"

        // Relaciones
        user -> system "Gestiona dominios empresariales"
        system -> externalERP "Importa datos de ventas"
        system -> externalCRM "Sincroniza información de clientes"
        dataConsumer -> system "Consulta y analiza datos en el Data Lake"
    }

    views {
        systemContext system "SystemContext" {
            include *
            autolayout lr
        }

        theme default
    }

}