/* =========================================================
   EKS OBSERVABILITY & SRE DATA MODEL (ORACLE)
   Author  : <your-name>
   DB      : Oracle 12c+
   ========================================================= */


/* =========================
   1. LOB_DATA
   ========================= */
CREATE TABLE lob_data (
    id      NUMBER PRIMARY KEY,
    vsad    VARCHAR2(100) NOT NULL,
    lob     VARCHAR2(100) NOT NULL
);

CREATE SEQUENCE seq_lob_data START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_lob_data_pk
BEFORE INSERT ON lob_data
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        SELECT seq_lob_data.NEXTVAL INTO :NEW.id FROM dual;
    END IF;
END;
/
  

/* =========================
   2. ENV_DATA
   ========================= */
CREATE TABLE env_data (
    id            NUMBER PRIMARY KEY,
    env_type      VARCHAR2(50) NOT NULL,
    env_sub_type  VARCHAR2(50)
);

CREATE SEQUENCE seq_env_data START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_env_data_pk
BEFORE INSERT ON env_data
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        SELECT seq_env_data.NEXTVAL INTO :NEW.id FROM dual;
    END IF;
END;
/
  

/* =========================
   3. KUBE_CLUSTER
   ========================= */
CREATE TABLE kube_cluster (
    id            NUMBER PRIMARY KEY,
    lob_vsad_id   NUMBER NOT NULL,
    env_id        NUMBER NOT NULL,
    cluster_name  VARCHAR2(150) NOT NULL,
    namespace     VARCHAR2(150),

    CONSTRAINT fk_kube_cluster_lob
        FOREIGN KEY (lob_vsad_id)
        REFERENCES lob_data(id),

    CONSTRAINT fk_kube_cluster_env
        FOREIGN KEY (env_id)
        REFERENCES env_data(id)
);

CREATE SEQUENCE seq_kube_cluster START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_kube_cluster_pk
BEFORE INSERT ON kube_cluster
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        SELECT seq_kube_cluster.NEXTVAL INTO :NEW.id FROM dual;
    END IF;
END;
/
  

/* =========================
   4. CLUSTER_SUMMARY
   ========================= */
CREATE TABLE cluster_summary (
    unique_id               NUMBER PRIMARY KEY,
    kube_cluster_id         NUMBER NOT NULL,
    resource_type           VARCHAR2(50),
    instance_type           VARCHAR2(100),

    total_cpu_allocated     NUMBER(10,2),
    total_cpu_used          NUMBER(10,2),
    total_memory_allocated  NUMBER(12,2),
    total_memory_used       NUMBER(12,2),

    os_type                 VARCHAR2(50),
    collected_at_timestamp  TIMESTAMP NOT NULL,

    CONSTRAINT fk_cluster_summary_cluster
        FOREIGN KEY (kube_cluster_id)
        REFERENCES kube_cluster(id)
);

CREATE SEQUENCE seq_cluster_summary START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_cluster_summary_pk
BEFORE INSERT ON cluster_summary
FOR EACH ROW
BEGIN
    IF :NEW.unique_id IS NULL THEN
        SELECT seq_cluster_summary.NEXTVAL INTO :NEW.unique_id FROM dual;
    END IF;
END;
/
  

/* =========================
   5. POD_CONFIG
   ========================= */
CREATE TABLE pod_config (
    unique_id               NUMBER PRIMARY KEY,
    kube_cluster_id         NUMBER NOT NULL,

    workload_type           VARCHAR2(50),
    workload_name           VARCHAR2(150),
    pod_name                VARCHAR2(150),
    container_name          VARCHAR2(150),

    cpu_request             NUMBER(10,2),
    cpu_limit               NUMBER(10,2),
    memory_request          NUMBER(12,2),
    memory_limit            NUMBER(12,2),

    image                   VARCHAR2(255),
    jvm_type                VARCHAR2(50),
    jvm_version             VARCHAR2(50),
    jvm_opts                CLOB,

    gc_type                 VARCHAR2(50),
    pod_spec                CLOB,

    baseline_version        VARCHAR2(50),
    collected_at_timestamp  TIMESTAMP NOT NULL,

    CONSTRAINT fk_pod_config_cluster
        FOREIGN KEY (kube_cluster_id)
        REFERENCES kube_cluster(id)
);

CREATE SEQUENCE seq_pod_config START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_pod_config_pk
BEFORE INSERT ON pod_config
FOR EACH ROW
BEGIN
    IF :NEW.unique_id IS NULL THEN
        SELECT seq_pod_config.NEXTVAL INTO :NEW.unique_id FROM dual;
    END IF;
END;
/
  

/* =========================
   6. RUNTIME_METRICS
   ========================= */
CREATE TABLE runtime_metrics (
    unique_id               NUMBER PRIMARY KEY,
    kube_cluster_id         NUMBER NOT NULL,

    resource_type_pod       VARCHAR2(50),
    resource_name           VARCHAR2(150),

    cpu_usage               NUMBER(10,2),
    cpu_utilization         NUMBER(10,2),
    memory_usage            NUMBER(12,2),
    memory_utilization      NUMBER(10,2),

    jvm_heap_used_mb        NUMBER(12,2),
    jvm_heap_max_mb         NUMBER(12,2),

    restart_count           NUMBER,
    thread_count            NUMBER,
    gc_pause_ms_avg         NUMBER(10,2),
    gc_time_seconds_total   NUMBER(12,2),

    collected_at_timestamp  TIMESTAMP NOT NULL,
    granularity_timestamp   TIMESTAMP,

    CONSTRAINT fk_runtime_metrics_cluster
        FOREIGN KEY (kube_cluster_id)
        REFERENCES kube_cluster(id)
);

CREATE SEQUENCE seq_runtime_metrics START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_runtime_metrics_pk
BEFORE INSERT ON runtime_metrics
FOR EACH ROW
BEGIN
    IF :NEW.unique_id IS NULL THEN
        SELECT seq_runtime_metrics.NEXTVAL INTO :NEW.unique_id FROM dual;
    END IF;
END;
/
  

/* =========================
   7. SERVICE_SUMMARY
   ========================= */
CREATE TABLE service_summary (
    unique_id               NUMBER PRIMARY KEY,
    kube_cluster_id         NUMBER NOT NULL,

    resource_type_deployment VARCHAR2(50),

    min_pods                NUMBER,
    max_pods                NUMBER,
    current_pods            NUMBER,

    tpm_per_pod_configured  NUMBER(10,2),
    tpm_current             NUMBER(10,2),

    number_of_errors        NUMBER,
    response_time_avg       NUMBER(10,2),
    response_time_p95       NUMBER(10,2),

    runtime_state           CLOB,
    collected_at_timestamp  TIMESTAMP NOT NULL,

    response_time_min       NUMBER(10,2),
    response_time_max       NUMBER(10,2),

    CONSTRAINT fk_service_summary_cluster
        FOREIGN KEY (kube_cluster_id)
        REFERENCES kube_cluster(id)
);

CREATE SEQUENCE seq_service_summary START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_service_summary_pk
BEFORE INSERT ON service_summary
FOR EACH ROW
BEGIN
    IF :NEW.unique_id IS NULL THEN
        SELECT seq_service_summary.NEXTVAL INTO :NEW.unique_id FROM dual;
    END IF;
END;
/
  

/* =========================
   8. SRE_RECOMMENDATIONS
   ========================= */
CREATE TABLE sre_recommendations (
    recommendation_id        NUMBER PRIMARY KEY,
    kube_cluster_id          NUMBER NOT NULL,

    scope_type               VARCHAR2(50),
    scope_name               VARCHAR2(150),

    recommendation_type      VARCHAR2(100),
    severity                 VARCHAR2(20),
    confidence_score         NUMBER(5,2),

    recommendation_text_human CLOB,
    technical_details        CLOB,
    expected_impact          CLOB,

    source                   VARCHAR2(50),
    created_at               TIMESTAMP NOT NULL,
    reviewed_at              TIMESTAMP,
    applied_at               TIMESTAMP,

    CONSTRAINT fk_recommendation_cluster
        FOREIGN KEY (kube_cluster_id)
        REFERENCES kube_cluster(id)
);

CREATE SEQUENCE seq_sre_recommendations START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_sre_recommendations_pk
BEFORE INSERT ON sre_recommendations
FOR EACH ROW
BEGIN
    IF :NEW.recommendation_id IS NULL THEN
        SELECT seq_sre_recommendations.NEXTVAL INTO :NEW.recommendation_id FROM dual;
    END IF;
END;
/
  

/* =========================
   9. COST_SAVINGS
   ========================= */
CREATE TABLE cost_savings (
    cost_saving_id        NUMBER PRIMARY KEY,
    recommendation_id     NUMBER NOT NULL,

    scope_type            VARCHAR2(50),
    resource_type         VARCHAR2(50),
    detected_reason       CLOB,

    current_cost_monthly  NUMBER(12,2),
    estimated_savings     NUMBER(12,2),
    realized_savings      NUMBER(12,2),

    CONSTRAINT fk_cost_savings_recommendation
        FOREIGN KEY (recommendation_id)
        REFERENCES sre_recommendations(recommendation_id)
);

CREATE SEQUENCE seq_cost_savings START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_cost_savings_pk
BEFORE INSERT ON cost_savings
FOR EACH ROW
BEGIN
    IF :NEW.cost_saving_id IS NULL THEN
        SELECT seq_cost_savings.NEXTVAL INTO :NEW.cost_saving_id FROM dual;
    END IF;
END;
/
  

/* =========================
   10. RESOURCE_COST
   ========================= */
CREATE TABLE resource_cost (
    id             NUMBER PRIMARY KEY,
    instance_type  VARCHAR2(100) NOT NULL,
    monthly_cost   NUMBER(12,2) NOT NULL
);

CREATE SEQUENCE seq_resource_cost START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_resource_cost_pk
BEFORE INSERT ON resource_cost
FOR EACH ROW
BEGIN
    IF :NEW.id IS NULL THEN
        SELECT seq_resource_cost.NEXTVAL INTO :NEW.id FROM dual;
    END IF;
END;
/
  

/* =========================================================
   END OF ORACLE SCHEMA
   ========================================================= */
