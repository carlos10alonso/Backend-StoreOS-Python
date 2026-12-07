--
-- PostgreSQL database dump
--

-- Dumped from database version 9.4.1
-- Dumped by pg_dump version 9.4.1
-- Started on 2026-11-29 20:45:17

SET statement_timeout = 0;
SET lock_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET client_min_messages = warning;

--
-- TOC entry 202 (class 3079 OID 11855)
-- Name: plpgsql; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS plpgsql WITH SCHEMA pg_catalog;


--
-- TOC entry 2242 (class 0 OID 0)
-- Dependencies: 202
-- Name: EXTENSION plpgsql; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION plpgsql IS 'PL/pgSQL procedural language';


SET search_path = public, pg_catalog;

SET default_tablespace = '';

SET default_with_oids = false;

--
-- TOC entry 187 (class 1259 OID 65576)
-- Name: alerta; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE alerta (
    id_alerta integer NOT NULL,
    mensaje text NOT NULL,
    fecha timestamp without time zone DEFAULT now() NOT NULL,
    leida boolean DEFAULT false NOT NULL,
    cantidad_momento integer NOT NULL,
    id_producto integer NOT NULL,
    id_estante integer,
    id_local integer,
    id_zona integer,
    id_almacen integer
);


ALTER TABLE alerta OWNER TO postgres;

--
-- TOC entry 172 (class 1259 OID 65546)
-- Name: alerta_id_alerta_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE alerta_id_alerta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE alerta_id_alerta_seq OWNER TO postgres;

--
-- TOC entry 2243 (class 0 OID 0)
-- Dependencies: 172
-- Name: alerta_id_alerta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE alerta_id_alerta_seq OWNED BY alerta.id_alerta;


--
-- TOC entry 188 (class 1259 OID 65584)
-- Name: almacen; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE almacen (
    id_almacen integer NOT NULL,
    nombre character varying(100) NOT NULL
);


ALTER TABLE almacen OWNER TO postgres;

--
-- TOC entry 173 (class 1259 OID 65548)
-- Name: almacen_id_almacen_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE almacen_id_almacen_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE almacen_id_almacen_seq OWNER TO postgres;

--
-- TOC entry 2244 (class 0 OID 0)
-- Dependencies: 173
-- Name: almacen_id_almacen_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE almacen_id_almacen_seq OWNED BY almacen.id_almacen;


--
-- TOC entry 189 (class 1259 OID 65587)
-- Name: categoria; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE categoria (
    id_categoria integer NOT NULL,
    nombre character varying(100) NOT NULL
);


ALTER TABLE categoria OWNER TO postgres;

--
-- TOC entry 174 (class 1259 OID 65550)
-- Name: categoria_id_categoria_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE categoria_id_categoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE categoria_id_categoria_seq OWNER TO postgres;

--
-- TOC entry 2245 (class 0 OID 0)
-- Dependencies: 174
-- Name: categoria_id_categoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE categoria_id_categoria_seq OWNED BY categoria.id_categoria;


--
-- TOC entry 190 (class 1259 OID 65590)
-- Name: cierre_turno; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE cierre_turno (
    id_cierre integer NOT NULL,
    fecha date NOT NULL,
    hora time without time zone NOT NULL,
    tipo character varying(20) NOT NULL,
    total_final numeric(12,2) DEFAULT 0 NOT NULL,
    id_usuario integer NOT NULL,
    id_estante integer NOT NULL,
    id_local integer NOT NULL,
    CONSTRAINT cierre_turno_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('diario'::character varying)::text, ('mensual'::character varying)::text])))
);


ALTER TABLE cierre_turno OWNER TO postgres;

--
-- TOC entry 175 (class 1259 OID 65552)
-- Name: cierre_turno_id_cierre_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE cierre_turno_id_cierre_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE cierre_turno_id_cierre_seq OWNER TO postgres;

--
-- TOC entry 2246 (class 0 OID 0)
-- Dependencies: 175
-- Name: cierre_turno_id_cierre_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE cierre_turno_id_cierre_seq OWNED BY cierre_turno.id_cierre;


--
-- TOC entry 191 (class 1259 OID 65595)
-- Name: detalle_cierre; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE detalle_cierre (
    id_detalle integer NOT NULL,
    id_cierre integer NOT NULL,
    id_producto integer NOT NULL,
    inicio integer DEFAULT 0 NOT NULL,
    entrada integer DEFAULT 0 NOT NULL,
    traslado integer DEFAULT 0 NOT NULL,
    ventas integer DEFAULT 0 NOT NULL,
    bajas integer DEFAULT 0 NOT NULL,
    total_disp integer DEFAULT 0 NOT NULL,
    importe numeric(12,2) DEFAULT 0 NOT NULL,
    final integer DEFAULT 0 NOT NULL
);


ALTER TABLE detalle_cierre OWNER TO postgres;

--
-- TOC entry 176 (class 1259 OID 65554)
-- Name: detalle_cierre_id_detalle_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE detalle_cierre_id_detalle_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE detalle_cierre_id_detalle_seq OWNER TO postgres;

--
-- TOC entry 2247 (class 0 OID 0)
-- Dependencies: 176
-- Name: detalle_cierre_id_detalle_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE detalle_cierre_id_detalle_seq OWNED BY detalle_cierre.id_detalle;


--
-- TOC entry 192 (class 1259 OID 65606)
-- Name: detalle_venta; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE detalle_venta (
    id_detalle_venta integer NOT NULL,
    id_venta integer NOT NULL,
    id_producto integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(10,2) NOT NULL,
    importe numeric(12,2) NOT NULL,
    CONSTRAINT detalle_venta_cantidad_check CHECK ((cantidad > 0)),
    CONSTRAINT detalle_venta_precio_unitario_check CHECK ((precio_unitario > (0)::numeric))
);


ALTER TABLE detalle_venta OWNER TO postgres;

--
-- TOC entry 177 (class 1259 OID 65556)
-- Name: detalle_venta_id_detalle_venta_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE detalle_venta_id_detalle_venta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE detalle_venta_id_detalle_venta_seq OWNER TO postgres;

--
-- TOC entry 2248 (class 0 OID 0)
-- Dependencies: 177
-- Name: detalle_venta_id_detalle_venta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE detalle_venta_id_detalle_venta_seq OWNED BY detalle_venta.id_detalle_venta;


--
-- TOC entry 193 (class 1259 OID 65611)
-- Name: estante; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE estante (
    id_estante integer NOT NULL,
    id_local integer NOT NULL,
    nombre character varying(100) NOT NULL
);


ALTER TABLE estante OWNER TO postgres;

--
-- TOC entry 178 (class 1259 OID 65558)
-- Name: estante_id_estante_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE estante_id_estante_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE estante_id_estante_seq OWNER TO postgres;

--
-- TOC entry 2249 (class 0 OID 0)
-- Dependencies: 178
-- Name: estante_id_estante_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE estante_id_estante_seq OWNED BY estante.id_estante;


--
-- TOC entry 194 (class 1259 OID 65614)
-- Name: local; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE local (
    id_local integer NOT NULL,
    nombre character varying(100) NOT NULL
);


ALTER TABLE local OWNER TO postgres;

--
-- TOC entry 179 (class 1259 OID 65560)
-- Name: local_id_local_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE local_id_local_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE local_id_local_seq OWNER TO postgres;

--
-- TOC entry 2250 (class 0 OID 0)
-- Dependencies: 179
-- Name: local_id_local_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE local_id_local_seq OWNED BY local.id_local;


--
-- TOC entry 195 (class 1259 OID 65617)
-- Name: movimiento; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE movimiento (
    id_movimiento integer NOT NULL,
    tipo character varying(20) NOT NULL,
    cantidad integer NOT NULL,
    motivo character varying(200),
    fecha_hora timestamp without time zone DEFAULT now() NOT NULL,
    id_producto integer NOT NULL,
    id_almacen integer,
    id_local integer,
    id_detalle integer,
    id_cierre integer,
    CONSTRAINT movimiento_cantidad_check CHECK ((cantidad > 0)),
    CONSTRAINT movimiento_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('entrada'::character varying)::text, ('traslado'::character varying)::text, ('devolucion'::character varying)::text, ('baja'::character varying)::text, ('devolucion_cliente'::character varying)::text, ('baja_cliente'::character varying)::text])))
);


ALTER TABLE movimiento OWNER TO postgres;

--
-- TOC entry 180 (class 1259 OID 65562)
-- Name: movimiento_id_movimiento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE movimiento_id_movimiento_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE movimiento_id_movimiento_seq OWNER TO postgres;

--
-- TOC entry 2251 (class 0 OID 0)
-- Dependencies: 180
-- Name: movimiento_id_movimiento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE movimiento_id_movimiento_seq OWNED BY movimiento.id_movimiento;


--
-- TOC entry 196 (class 1259 OID 65623)
-- Name: pago; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE pago (
    id_pago integer NOT NULL,
    fecha date NOT NULL,
    salario_base numeric(12,2) DEFAULT 0 NOT NULL,
    comision numeric(12,2) DEFAULT 0 NOT NULL,
    monto numeric(12,2) NOT NULL,
    periodo character varying(50) NOT NULL,
    id_trabajador integer NOT NULL,
    CONSTRAINT pago_monto_check CHECK ((monto > (0)::numeric))
);


ALTER TABLE pago OWNER TO postgres;

--
-- TOC entry 181 (class 1259 OID 65564)
-- Name: pago_id_pago_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE pago_id_pago_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE pago_id_pago_seq OWNER TO postgres;

--
-- TOC entry 2252 (class 0 OID 0)
-- Dependencies: 181
-- Name: pago_id_pago_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE pago_id_pago_seq OWNED BY pago.id_pago;


--
-- TOC entry 197 (class 1259 OID 65629)
-- Name: producto; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE producto (
    id_producto integer NOT NULL,
    nombre character varying(150) NOT NULL,
    precio_venta numeric(10,2) NOT NULL,
    precio_costo numeric(10,2) NOT NULL,
    cantidad_minima integer NOT NULL,
    id_categoria integer NOT NULL,
    id_estante integer,
    id_local integer,
    id_zona integer,
    id_almacen integer,
    cantidad integer DEFAULT 0 NOT NULL,
    CONSTRAINT producto_cantidad_check CHECK ((cantidad >= 0)),
    CONSTRAINT producto_precio_costo_check CHECK ((precio_costo > (0)::numeric)),
    CONSTRAINT producto_precio_venta_check CHECK ((precio_venta > (0)::numeric)),
    CONSTRAINT producto_stock_minimo_check CHECK ((cantidad_minima >= 0))
);


ALTER TABLE producto OWNER TO postgres;

--
-- TOC entry 182 (class 1259 OID 65566)
-- Name: producto_id_producto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE producto_id_producto_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE producto_id_producto_seq OWNER TO postgres;

--
-- TOC entry 2253 (class 0 OID 0)
-- Dependencies: 182
-- Name: producto_id_producto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE producto_id_producto_seq OWNED BY producto.id_producto;


--
-- TOC entry 198 (class 1259 OID 65637)
-- Name: trabajador; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE trabajador (
    id_trabajador integer NOT NULL,
    nombre character varying(100) NOT NULL,
    carnet_identidad character varying(20) NOT NULL,
    cargo character varying(50) NOT NULL,
    tipo_pago character varying(20) NOT NULL,
    salario_base numeric(12,2) DEFAULT 0 NOT NULL,
    porcentaje_comision numeric(5,2) DEFAULT 0 NOT NULL,
    id_usuario integer,
    id_local integer NOT NULL,
    CONSTRAINT trabajador_porcentaje_comision_check CHECK (((porcentaje_comision >= (0)::numeric) AND (porcentaje_comision <= (100)::numeric))),
    CONSTRAINT trabajador_tipo_pago_check CHECK (((tipo_pago)::text = ANY (ARRAY[('fijo'::character varying)::text, ('fijo_comision'::character varying)::text, ('por_hora'::character varying)::text, ('comision'::character varying)::text])))
);


ALTER TABLE trabajador OWNER TO postgres;

--
-- TOC entry 183 (class 1259 OID 65568)
-- Name: trabajador_id_trabajador_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE trabajador_id_trabajador_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE trabajador_id_trabajador_seq OWNER TO postgres;

--
-- TOC entry 2254 (class 0 OID 0)
-- Dependencies: 183
-- Name: trabajador_id_trabajador_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE trabajador_id_trabajador_seq OWNED BY trabajador.id_trabajador;


--
-- TOC entry 199 (class 1259 OID 65644)
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE usuario (
    id_usuario integer NOT NULL,
    nombre character varying(100) NOT NULL,
    contrasena character varying(255) NOT NULL,
    rol character varying(20) NOT NULL,
    id_local integer,
    id_almacen integer,
    CONSTRAINT usuario_rol_check CHECK (((rol)::text = ANY (ARRAY[('admin'::character varying)::text, ('vendedor'::character varying)::text, ('almacenero'::character varying)::text])))
);


ALTER TABLE usuario OWNER TO postgres;

--
-- TOC entry 184 (class 1259 OID 65570)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE usuario_id_usuario_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE usuario_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 2255 (class 0 OID 0)
-- Dependencies: 184
-- Name: usuario_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE usuario_id_usuario_seq OWNED BY usuario.id_usuario;


--
-- TOC entry 200 (class 1259 OID 65648)
-- Name: venta; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE venta (
    id_venta integer NOT NULL,
    fecha date NOT NULL,
    hora time without time zone NOT NULL,
    total numeric(12,2) DEFAULT 0 NOT NULL,
    comision numeric(12,2) DEFAULT 0 NOT NULL,
    id_cierre integer,
    id_usuario integer NOT NULL
);


ALTER TABLE venta OWNER TO postgres;

--
-- TOC entry 185 (class 1259 OID 65572)
-- Name: venta_id_venta_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE venta_id_venta_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE venta_id_venta_seq OWNER TO postgres;

--
-- TOC entry 2256 (class 0 OID 0)
-- Dependencies: 185
-- Name: venta_id_venta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE venta_id_venta_seq OWNED BY venta.id_venta;


--
-- TOC entry 201 (class 1259 OID 65653)
-- Name: zona_almacen; Type: TABLE; Schema: public; Owner: postgres; Tablespace: 
--

CREATE TABLE zona_almacen (
    id_zona integer NOT NULL,
    id_almacen integer NOT NULL,
    nombre character varying(100) NOT NULL
);


ALTER TABLE zona_almacen OWNER TO postgres;

--
-- TOC entry 186 (class 1259 OID 65574)
-- Name: zona_almacen_id_zona_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE zona_almacen_id_zona_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE zona_almacen_id_zona_seq OWNER TO postgres;

--
-- TOC entry 2257 (class 0 OID 0)
-- Dependencies: 186
-- Name: zona_almacen_id_zona_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE zona_almacen_id_zona_seq OWNED BY zona_almacen.id_zona;


--
-- TOC entry 1968 (class 2604 OID 65656)
-- Name: id_alerta; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY alerta ALTER COLUMN id_alerta SET DEFAULT nextval('alerta_id_alerta_seq'::regclass);


--
-- TOC entry 1969 (class 2604 OID 65657)
-- Name: id_almacen; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY almacen ALTER COLUMN id_almacen SET DEFAULT nextval('almacen_id_almacen_seq'::regclass);


--
-- TOC entry 1970 (class 2604 OID 65658)
-- Name: id_categoria; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY categoria ALTER COLUMN id_categoria SET DEFAULT nextval('categoria_id_categoria_seq'::regclass);


--
-- TOC entry 1972 (class 2604 OID 65659)
-- Name: id_cierre; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY cierre_turno ALTER COLUMN id_cierre SET DEFAULT nextval('cierre_turno_id_cierre_seq'::regclass);


--
-- TOC entry 1982 (class 2604 OID 65660)
-- Name: id_detalle; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_cierre ALTER COLUMN id_detalle SET DEFAULT nextval('detalle_cierre_id_detalle_seq'::regclass);


--
-- TOC entry 1983 (class 2604 OID 65661)
-- Name: id_detalle_venta; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_venta ALTER COLUMN id_detalle_venta SET DEFAULT nextval('detalle_venta_id_detalle_venta_seq'::regclass);


--
-- TOC entry 1986 (class 2604 OID 65662)
-- Name: id_estante; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY estante ALTER COLUMN id_estante SET DEFAULT nextval('estante_id_estante_seq'::regclass);


--
-- TOC entry 1987 (class 2604 OID 65663)
-- Name: id_local; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY local ALTER COLUMN id_local SET DEFAULT nextval('local_id_local_seq'::regclass);


--
-- TOC entry 1989 (class 2604 OID 65664)
-- Name: id_movimiento; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY movimiento ALTER COLUMN id_movimiento SET DEFAULT nextval('movimiento_id_movimiento_seq'::regclass);


--
-- TOC entry 1994 (class 2604 OID 65665)
-- Name: id_pago; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY pago ALTER COLUMN id_pago SET DEFAULT nextval('pago_id_pago_seq'::regclass);


--
-- TOC entry 1997 (class 2604 OID 65666)
-- Name: id_producto; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY producto ALTER COLUMN id_producto SET DEFAULT nextval('producto_id_producto_seq'::regclass);


--
-- TOC entry 2004 (class 2604 OID 65667)
-- Name: id_trabajador; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY trabajador ALTER COLUMN id_trabajador SET DEFAULT nextval('trabajador_id_trabajador_seq'::regclass);


--
-- TOC entry 2007 (class 2604 OID 65668)
-- Name: id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY usuario ALTER COLUMN id_usuario SET DEFAULT nextval('usuario_id_usuario_seq'::regclass);


--
-- TOC entry 2011 (class 2604 OID 65669)
-- Name: id_venta; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY venta ALTER COLUMN id_venta SET DEFAULT nextval('venta_id_venta_seq'::regclass);


--
-- TOC entry 2012 (class 2604 OID 65670)
-- Name: id_zona; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY zona_almacen ALTER COLUMN id_zona SET DEFAULT nextval('zona_almacen_id_zona_seq'::regclass);


--
-- TOC entry 2220 (class 0 OID 65576)
-- Dependencies: 187
-- Data for Name: alerta; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY alerta (id_alerta, mensaje, fecha, leida, cantidad_momento, id_producto, id_estante, id_local, id_zona, id_almacen) FROM stdin;
\.


--
-- TOC entry 2258 (class 0 OID 0)
-- Dependencies: 172
-- Name: alerta_id_alerta_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('alerta_id_alerta_seq', 1, false);


--
-- TOC entry 2221 (class 0 OID 65584)
-- Dependencies: 188
-- Data for Name: almacen; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY almacen (id_almacen, nombre) FROM stdin;
1	Almacen Principal
\.


--
-- TOC entry 2259 (class 0 OID 0)
-- Dependencies: 173
-- Name: almacen_id_almacen_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('almacen_id_almacen_seq', 1, true);


--
-- TOC entry 2222 (class 0 OID 65587)
-- Dependencies: 189
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY categoria (id_categoria, nombre) FROM stdin;
\.


--
-- TOC entry 2260 (class 0 OID 0)
-- Dependencies: 174
-- Name: categoria_id_categoria_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('categoria_id_categoria_seq', 1, false);


--
-- TOC entry 2223 (class 0 OID 65590)
-- Dependencies: 190
-- Data for Name: cierre_turno; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY cierre_turno (id_cierre, fecha, hora, tipo, total_final, id_usuario, id_estante, id_local) FROM stdin;
\.


--
-- TOC entry 2261 (class 0 OID 0)
-- Dependencies: 175
-- Name: cierre_turno_id_cierre_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('cierre_turno_id_cierre_seq', 1, false);


--
-- TOC entry 2224 (class 0 OID 65595)
-- Dependencies: 191
-- Data for Name: detalle_cierre; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY detalle_cierre (id_detalle, id_cierre, id_producto, inicio, entrada, traslado, ventas, bajas, total_disp, importe, final) FROM stdin;
\.


--
-- TOC entry 2262 (class 0 OID 0)
-- Dependencies: 176
-- Name: detalle_cierre_id_detalle_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('detalle_cierre_id_detalle_seq', 1, false);


--
-- TOC entry 2225 (class 0 OID 65606)
-- Dependencies: 192
-- Data for Name: detalle_venta; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY detalle_venta (id_detalle_venta, id_venta, id_producto, cantidad, precio_unitario, importe) FROM stdin;
\.


--
-- TOC entry 2263 (class 0 OID 0)
-- Dependencies: 177
-- Name: detalle_venta_id_detalle_venta_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('detalle_venta_id_detalle_venta_seq', 1, false);


--
-- TOC entry 2226 (class 0 OID 65611)
-- Dependencies: 193
-- Data for Name: estante; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY estante (id_estante, id_local, nombre) FROM stdin;
\.


--
-- TOC entry 2264 (class 0 OID 0)
-- Dependencies: 178
-- Name: estante_id_estante_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('estante_id_estante_seq', 1, false);


--
-- TOC entry 2227 (class 0 OID 65614)
-- Dependencies: 194
-- Data for Name: local; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY local (id_local, nombre) FROM stdin;
\.


--
-- TOC entry 2265 (class 0 OID 0)
-- Dependencies: 179
-- Name: local_id_local_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('local_id_local_seq', 1, false);


--
-- TOC entry 2228 (class 0 OID 65617)
-- Dependencies: 195
-- Data for Name: movimiento; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY movimiento (id_movimiento, tipo, cantidad, motivo, fecha_hora, id_producto, id_almacen, id_local, id_detalle, id_cierre) FROM stdin;
\.


--
-- TOC entry 2266 (class 0 OID 0)
-- Dependencies: 180
-- Name: movimiento_id_movimiento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('movimiento_id_movimiento_seq', 1, false);


--
-- TOC entry 2229 (class 0 OID 65623)
-- Dependencies: 196
-- Data for Name: pago; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY pago (id_pago, fecha, salario_base, comision, monto, periodo, id_trabajador) FROM stdin;
\.


--
-- TOC entry 2267 (class 0 OID 0)
-- Dependencies: 181
-- Name: pago_id_pago_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('pago_id_pago_seq', 1, false);


--
-- TOC entry 2230 (class 0 OID 65629)
-- Dependencies: 197
-- Data for Name: producto; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY producto (id_producto, nombre, precio_venta, precio_costo, cantidad_minima, id_categoria, id_estante, id_local, id_zona, id_almacen, cantidad) FROM stdin;
\.


--
-- TOC entry 2268 (class 0 OID 0)
-- Dependencies: 182
-- Name: producto_id_producto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('producto_id_producto_seq', 1, false);


--
-- TOC entry 2231 (class 0 OID 65637)
-- Dependencies: 198
-- Data for Name: trabajador; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY trabajador (id_trabajador, nombre, carnet_identidad, cargo, tipo_pago, salario_base, porcentaje_comision, id_usuario, id_local) FROM stdin;
\.


--
-- TOC entry 2269 (class 0 OID 0)
-- Dependencies: 183
-- Name: trabajador_id_trabajador_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('trabajador_id_trabajador_seq', 1, false);


--
-- TOC entry 2232 (class 0 OID 65644)
-- Dependencies: 199
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY usuario (id_usuario, nombre, contrasena, rol, id_local, id_almacen) FROM stdin;
1	carlos	1234	admin	\N	\N
\.


--
-- TOC entry 2270 (class 0 OID 0)
-- Dependencies: 184
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('usuario_id_usuario_seq', 1, true);


--
-- TOC entry 2233 (class 0 OID 65648)
-- Dependencies: 200
-- Data for Name: venta; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY venta (id_venta, fecha, hora, total, comision, id_cierre, id_usuario) FROM stdin;
\.


--
-- TOC entry 2271 (class 0 OID 0)
-- Dependencies: 185
-- Name: venta_id_venta_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('venta_id_venta_seq', 1, false);


--
-- TOC entry 2234 (class 0 OID 65653)
-- Dependencies: 201
-- Data for Name: zona_almacen; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY zona_almacen (id_zona, id_almacen, nombre) FROM stdin;
\.


--
-- TOC entry 2272 (class 0 OID 0)
-- Dependencies: 186
-- Name: zona_almacen_id_zona_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('zona_almacen_id_zona_seq', 1, false);


--
-- TOC entry 2014 (class 2606 OID 65672)
-- Name: alerta_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY alerta
    ADD CONSTRAINT alerta_pkey PRIMARY KEY (id_alerta);


--
-- TOC entry 2018 (class 2606 OID 65674)
-- Name: almacen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY almacen
    ADD CONSTRAINT almacen_pkey PRIMARY KEY (id_almacen);


--
-- TOC entry 2020 (class 2606 OID 65678)
-- Name: categoria_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY categoria
    ADD CONSTRAINT categoria_nombre_key UNIQUE (nombre);


--
-- TOC entry 2022 (class 2606 OID 65676)
-- Name: categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY categoria
    ADD CONSTRAINT categoria_pkey PRIMARY KEY (id_categoria);


--
-- TOC entry 2024 (class 2606 OID 65680)
-- Name: cierre_turno_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY cierre_turno
    ADD CONSTRAINT cierre_turno_pkey PRIMARY KEY (id_cierre);


--
-- TOC entry 2029 (class 2606 OID 65682)
-- Name: detalle_cierre_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY detalle_cierre
    ADD CONSTRAINT detalle_cierre_pkey PRIMARY KEY (id_detalle, id_cierre);


--
-- TOC entry 2033 (class 2606 OID 65684)
-- Name: detalle_venta_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY detalle_venta
    ADD CONSTRAINT detalle_venta_pkey PRIMARY KEY (id_detalle_venta, id_venta);


--
-- TOC entry 2037 (class 2606 OID 65686)
-- Name: estante_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY estante
    ADD CONSTRAINT estante_pkey PRIMARY KEY (id_estante, id_local);


--
-- TOC entry 2040 (class 2606 OID 65688)
-- Name: local_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY local
    ADD CONSTRAINT local_pkey PRIMARY KEY (id_local);


--
-- TOC entry 2045 (class 2606 OID 65690)
-- Name: movimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY movimiento
    ADD CONSTRAINT movimiento_pkey PRIMARY KEY (id_movimiento);


--
-- TOC entry 2048 (class 2606 OID 65692)
-- Name: pago_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY pago
    ADD CONSTRAINT pago_pkey PRIMARY KEY (id_pago);


--
-- TOC entry 2053 (class 2606 OID 65694)
-- Name: producto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY producto
    ADD CONSTRAINT producto_pkey PRIMARY KEY (id_producto);


--
-- TOC entry 2057 (class 2606 OID 65698)
-- Name: trabajador_cedula_key; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY trabajador
    ADD CONSTRAINT trabajador_cedula_key UNIQUE (carnet_identidad);


--
-- TOC entry 2059 (class 2606 OID 65696)
-- Name: trabajador_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY trabajador
    ADD CONSTRAINT trabajador_pkey PRIMARY KEY (id_trabajador);


--
-- TOC entry 2061 (class 2606 OID 65702)
-- Name: usuario_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY usuario
    ADD CONSTRAINT usuario_nombre_key UNIQUE (nombre);


--
-- TOC entry 2063 (class 2606 OID 65700)
-- Name: usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 2067 (class 2606 OID 65704)
-- Name: venta_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY venta
    ADD CONSTRAINT venta_pkey PRIMARY KEY (id_venta);


--
-- TOC entry 2070 (class 2606 OID 65706)
-- Name: zona_almacen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres; Tablespace: 
--

ALTER TABLE ONLY zona_almacen
    ADD CONSTRAINT zona_almacen_pkey PRIMARY KEY (id_zona, id_almacen);


--
-- TOC entry 2015 (class 1259 OID 65707)
-- Name: idx_alerta_leida; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_alerta_leida ON alerta USING btree (leida);


--
-- TOC entry 2016 (class 1259 OID 65708)
-- Name: idx_alerta_producto; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_alerta_producto ON alerta USING btree (id_producto);


--
-- TOC entry 2025 (class 1259 OID 65709)
-- Name: idx_cierre_estante; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_cierre_estante ON cierre_turno USING btree (id_estante, id_local);


--
-- TOC entry 2026 (class 1259 OID 65710)
-- Name: idx_cierre_fecha; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_cierre_fecha ON cierre_turno USING btree (fecha);


--
-- TOC entry 2027 (class 1259 OID 65711)
-- Name: idx_cierre_usuario; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_cierre_usuario ON cierre_turno USING btree (id_usuario);


--
-- TOC entry 2030 (class 1259 OID 65712)
-- Name: idx_detalle_cierre; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_detalle_cierre ON detalle_cierre USING btree (id_cierre);


--
-- TOC entry 2031 (class 1259 OID 65713)
-- Name: idx_detalle_producto; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_detalle_producto ON detalle_cierre USING btree (id_producto);


--
-- TOC entry 2034 (class 1259 OID 65714)
-- Name: idx_detalle_venta; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_detalle_venta ON detalle_venta USING btree (id_venta);


--
-- TOC entry 2035 (class 1259 OID 65715)
-- Name: idx_detalle_venta_producto; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_detalle_venta_producto ON detalle_venta USING btree (id_producto);


--
-- TOC entry 2038 (class 1259 OID 65716)
-- Name: idx_estante_local; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_estante_local ON estante USING btree (id_local);


--
-- TOC entry 2041 (class 1259 OID 65717)
-- Name: idx_movimiento_almacen; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_movimiento_almacen ON movimiento USING btree (id_almacen);


--
-- TOC entry 2042 (class 1259 OID 65718)
-- Name: idx_movimiento_local; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_movimiento_local ON movimiento USING btree (id_local);


--
-- TOC entry 2043 (class 1259 OID 65719)
-- Name: idx_movimiento_producto; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_movimiento_producto ON movimiento USING btree (id_producto);


--
-- TOC entry 2046 (class 1259 OID 65720)
-- Name: idx_pago_trabajador; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_pago_trabajador ON pago USING btree (id_trabajador);


--
-- TOC entry 2049 (class 1259 OID 65721)
-- Name: idx_producto_categoria; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_producto_categoria ON producto USING btree (id_categoria);


--
-- TOC entry 2050 (class 1259 OID 65722)
-- Name: idx_producto_estante; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_producto_estante ON producto USING btree (id_estante, id_local);


--
-- TOC entry 2051 (class 1259 OID 65723)
-- Name: idx_producto_zona; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_producto_zona ON producto USING btree (id_zona, id_almacen);


--
-- TOC entry 2054 (class 1259 OID 65724)
-- Name: idx_trabajador_local; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_trabajador_local ON trabajador USING btree (id_local);


--
-- TOC entry 2055 (class 1259 OID 65725)
-- Name: idx_trabajador_usuario; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_trabajador_usuario ON trabajador USING btree (id_usuario);


--
-- TOC entry 2064 (class 1259 OID 65726)
-- Name: idx_venta_cierre; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_venta_cierre ON venta USING btree (id_cierre);


--
-- TOC entry 2065 (class 1259 OID 65727)
-- Name: idx_venta_usuario; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_venta_usuario ON venta USING btree (id_usuario);


--
-- TOC entry 2068 (class 1259 OID 65728)
-- Name: idx_zona_almacen; Type: INDEX; Schema: public; Owner: postgres; Tablespace: 
--

CREATE INDEX idx_zona_almacen ON zona_almacen USING btree (id_almacen);


--
-- TOC entry 2071 (class 2606 OID 65729)
-- Name: fk_alerta_estante; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY alerta
    ADD CONSTRAINT fk_alerta_estante FOREIGN KEY (id_estante, id_local) REFERENCES estante(id_estante, id_local) ON DELETE CASCADE;


--
-- TOC entry 2072 (class 2606 OID 65734)
-- Name: fk_alerta_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY alerta
    ADD CONSTRAINT fk_alerta_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE;


--
-- TOC entry 2073 (class 2606 OID 65739)
-- Name: fk_alerta_zona; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY alerta
    ADD CONSTRAINT fk_alerta_zona FOREIGN KEY (id_zona, id_almacen) REFERENCES zona_almacen(id_zona, id_almacen) ON DELETE CASCADE;


--
-- TOC entry 2074 (class 2606 OID 65744)
-- Name: fk_cierre_estante; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY cierre_turno
    ADD CONSTRAINT fk_cierre_estante FOREIGN KEY (id_estante, id_local) REFERENCES estante(id_estante, id_local);


--
-- TOC entry 2075 (class 2606 OID 65749)
-- Name: fk_cierre_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY cierre_turno
    ADD CONSTRAINT fk_cierre_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario);


--
-- TOC entry 2076 (class 2606 OID 65754)
-- Name: fk_detalle_cierre; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_cierre
    ADD CONSTRAINT fk_detalle_cierre FOREIGN KEY (id_cierre) REFERENCES cierre_turno(id_cierre) ON DELETE CASCADE;


--
-- TOC entry 2077 (class 2606 OID 65759)
-- Name: fk_detalle_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_cierre
    ADD CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto);


--
-- TOC entry 2078 (class 2606 OID 65764)
-- Name: fk_detalle_venta; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_venta
    ADD CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES venta(id_venta) ON DELETE CASCADE;


--
-- TOC entry 2079 (class 2606 OID 65769)
-- Name: fk_detalle_venta_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY detalle_venta
    ADD CONSTRAINT fk_detalle_venta_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto);


--
-- TOC entry 2080 (class 2606 OID 65774)
-- Name: fk_estante_local; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY estante
    ADD CONSTRAINT fk_estante_local FOREIGN KEY (id_local) REFERENCES local(id_local) ON DELETE CASCADE;


--
-- TOC entry 2081 (class 2606 OID 65779)
-- Name: fk_movimiento_almacen; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY movimiento
    ADD CONSTRAINT fk_movimiento_almacen FOREIGN KEY (id_almacen) REFERENCES almacen(id_almacen);


--
-- TOC entry 2082 (class 2606 OID 65784)
-- Name: fk_movimiento_detalle; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY movimiento
    ADD CONSTRAINT fk_movimiento_detalle FOREIGN KEY (id_detalle, id_cierre) REFERENCES detalle_cierre(id_detalle, id_cierre) ON DELETE CASCADE;


--
-- TOC entry 2083 (class 2606 OID 65789)
-- Name: fk_movimiento_local; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY movimiento
    ADD CONSTRAINT fk_movimiento_local FOREIGN KEY (id_local) REFERENCES local(id_local);


--
-- TOC entry 2084 (class 2606 OID 65794)
-- Name: fk_movimiento_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY movimiento
    ADD CONSTRAINT fk_movimiento_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto);


--
-- TOC entry 2085 (class 2606 OID 65799)
-- Name: fk_pago_trabajador; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY pago
    ADD CONSTRAINT fk_pago_trabajador FOREIGN KEY (id_trabajador) REFERENCES trabajador(id_trabajador) ON DELETE CASCADE;


--
-- TOC entry 2086 (class 2606 OID 65804)
-- Name: fk_producto_categoria; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY producto
    ADD CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria);


--
-- TOC entry 2087 (class 2606 OID 65809)
-- Name: fk_producto_estante; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY producto
    ADD CONSTRAINT fk_producto_estante FOREIGN KEY (id_estante, id_local) REFERENCES estante(id_estante, id_local);


--
-- TOC entry 2088 (class 2606 OID 65814)
-- Name: fk_producto_zona; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY producto
    ADD CONSTRAINT fk_producto_zona FOREIGN KEY (id_zona, id_almacen) REFERENCES zona_almacen(id_zona, id_almacen);


--
-- TOC entry 2089 (class 2606 OID 65819)
-- Name: fk_trabajador_local; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY trabajador
    ADD CONSTRAINT fk_trabajador_local FOREIGN KEY (id_local) REFERENCES local(id_local);


--
-- TOC entry 2090 (class 2606 OID 65824)
-- Name: fk_trabajador_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY trabajador
    ADD CONSTRAINT fk_trabajador_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE SET NULL;


--
-- TOC entry 2093 (class 2606 OID 65839)
-- Name: fk_venta_cierre; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY venta
    ADD CONSTRAINT fk_venta_cierre FOREIGN KEY (id_cierre) REFERENCES cierre_turno(id_cierre) ON DELETE CASCADE;


--
-- TOC entry 2094 (class 2606 OID 65844)
-- Name: fk_venta_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY venta
    ADD CONSTRAINT fk_venta_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario);


--
-- TOC entry 2095 (class 2606 OID 65849)
-- Name: fk_zona_almacen; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY zona_almacen
    ADD CONSTRAINT fk_zona_almacen FOREIGN KEY (id_almacen) REFERENCES almacen(id_almacen) ON DELETE CASCADE;


--
-- TOC entry 2091 (class 2606 OID 65829)
-- Name: usuario_id_almacen_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY usuario
    ADD CONSTRAINT usuario_id_almacen_fkey FOREIGN KEY (id_almacen) REFERENCES almacen(id_almacen) ON DELETE SET NULL;


--
-- TOC entry 2092 (class 2606 OID 65834)
-- Name: usuario_id_local_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY usuario
    ADD CONSTRAINT usuario_id_local_fkey FOREIGN KEY (id_local) REFERENCES local(id_local) ON DELETE SET NULL;


--
-- TOC entry 2241 (class 0 OID 0)
-- Dependencies: 5
-- Name: public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM postgres;
GRANT ALL ON SCHEMA public TO postgres;
GRANT ALL ON SCHEMA public TO PUBLIC;


-- Completed on 2026-11-29 20:45:17

--
-- PostgreSQL database dump complete
--

