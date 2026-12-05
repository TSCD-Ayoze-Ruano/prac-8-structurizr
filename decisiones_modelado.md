# Decisiones de Modelado Relevantes — Práctica 8 (Structurizr y Modelo C4)

Este documento recoge y justifica tres decisiones de modelado arquitectónico relevantes adoptadas durante el desarrollo de la práctica sobre la **Plataforma Empresarial DDD** en AWS utilizando **Structurizr DSL** y el **modelo C4**.

---

## 1. Descomposición en microservicios autónomos (DDD) con persistencia políglota y desacoplamiento analítico

### Decisión tomada
Modelar los tres dominios de negocio (**Ventas**, **Clientes** e **Inventario**) como contenedores independientes dentro de `Plataforma Empresarial DDD`, asignando a cada uno una pila tecnológica y un motor de persistencia adaptado a su naturaleza (*Spring Boot + PostgreSQL en AWS RDS* para datos transaccionales de ventas, *Python Flask + DynamoDB* para clientes y *Node.js + MongoDB Atlas* para logística/existencias). Asimismo, se desacopló la carga operacional de la analítica mediante un flujo ETL dedicado (`AWS Glue`) hacia un *Data Lake* en `Amazon S3`, un *Data Warehouse* en `Amazon Redshift` y el panel en `AWS QuickSight`.

### Alternativas consideradas
- **Base de datos compartida o monolito modular:** simplificaría inicialmente la infraestructura, pero generaría acoplamiento fuerte entre dominios y cuellos de botella en despliegues y escalado.
- **Consultas analíticas directas sobre las bases operacionales:** evitaría construir el pipeline ETL, pero degradaría el rendimiento transaccional de los microservicios y dificultaría la correlación de datos entre dominios.

### Justificación e impacto
La separación por *bounded contexts* permite que cada equipo evolucione, escale y despliegue su microservicio de forma independiente sobre Amazon ECS con Fargate. Al mismo tiempo, canalizar la ingesta analítica a través de `AWS Glue` hacia `Amazon S3` protege los sistemas operacionales y ofrece a `Data Warehouse` y `Científico de Datos` un repositorio unificado y gobernado.

---

## 2. Explicitación de límites de confianza (*Trust Boundaries*) y servicios transversales de seguridad y observabilidad

### Decisión tomada
En las extensiones **R1** y **R2**, se modelaron explícitamente tres zonas de confianza mediante bloques `group` y la propiedad `"structurizr.groupSeparator" "/"`: **Usuarios Internos**, **Plataforma AWS (VPC Privada)** y **Sistemas Externos (Terceros)**. Se etiquetaron las relaciones que cruzan fronteras con su protocolo y mecanismo de autenticación (`HTTPS / SSO`, `IAM / S3 API`, `REST API / TLS`) y se añadieron dos contenedores transversales de infraestructura: **Observabilidad y Logs** (*Amazon CloudWatch*) y **Gestión de Secretos** (*AWS Secrets Manager*), conectados mediante relaciones diferenciadas por etiquetas (`Observabilidad` y `Seguridad`).

### Alternativas consideradas
- **Omitir límites de confianza y servicios transversales en el nivel de contenedores:** produciría un diagrama más simple, pero ocultaría los puntos críticos de exposición, la gestión de credenciales y la trazabilidad de ejecución.
- **Representar los secretos y logs como meras anotaciones de texto:** impediría visualizar qué contenedores concretos consumen credenciales o emiten telemetría.

### Justificación e impacto
Hacer visibles las fronteras de confianza y los canales seguros (`IAM / TLS`) facilita las revisiones de seguridad desde el diseño (*threat modeling*), deja constancia de que ninguna credencial de base de datos o API externa reside en código estático (rotación centralizada en *Secrets Manager*) y asegura la observabilidad uniforme tanto de los microservicios como de los trabajos ETL de *AWS Glue*.

---

## 3. Enfoque de "modelo único, múltiples vistas" con filtrado por etiquetas y vista dinámica

### Decisión tomada
En la extensión **R3**, en lugar de crear archivos `.dsl` independientes para cada diagrama, se mantuvo una única definición lógica en el bloque `model` y se añadieron vistas especializadas en `views`: una vista filtrada (`03_Flujo_Ingesta_DataLake`) que selecciona únicamente los elementos del flujo de ingesta (`include`) y excluye las relaciones transversales (`exclude "relationship.tag==Observabilidad"` y `exclude "relationship.tag==Seguridad"`), junto con una vista secuencial `dynamic` (`04_Secuencia_DataLake`) que ordena cronológicamente los pasos de ingesta y consumo en el *Data Lake*.

### Alternativas consideradas
- **Mantener un archivo DSL separado por cada diagrama:** obligaría a replicar definiciones de contenedores y relaciones, introduciendo riesgo de inconsistencias al evolucionar la arquitectura.
- **Utilizar únicamente la vista completa de contenedores:** a medida que crecen los enlaces de observabilidad y seguridad, la vista general gana complejidad visual y dificulta explicar un flujo específico (como el pipeline hacia el *Data Lake*).

### Justificación e impacto
Separar el modelo lógico de sus vistas garantiza una única fuente de verdad (*single source of truth*) versionable en Git: cualquier cambio en un contenedor o relación se propaga automáticamente a todas las vistas. Además, el filtrado por etiquetas y la vista dinámica reducen la carga cognitiva y permiten adaptar la comunicación arquitectónica a distintas audiencias (seguridad, ingeniería de datos o negocio) sin duplicar esfuerzo de mantenimiento.
