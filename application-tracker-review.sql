--
-- PostgreSQL database dump
--

\restrict c3rZvaGBnHilosMNhCcqqGWcelZcZ6RqrZP2U7xZQYo0SYjJrdpcG66FjR24rjN

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: application_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.application_events (
    id uuid NOT NULL,
    application_id uuid NOT NULL,
    raw_event_id uuid,
    status character varying(32) NOT NULL,
    confidence integer DEFAULT 0 NOT NULL,
    source character varying(32) DEFAULT 'automatic'::character varying NOT NULL,
    occurred_at timestamp with time zone NOT NULL
);


--
-- Name: applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.applications (
    id uuid NOT NULL,
    dedup_key character varying(512) NOT NULL,
    company_id uuid,
    company_name character varying(255),
    role character varying(512),
    ats character varying(128),
    external_id character varying(255),
    url text NOT NULL,
    status character varying(32) DEFAULT 'viewed'::character varying NOT NULL,
    status_source character varying(32) DEFAULT 'automatic'::character varying NOT NULL,
    confidence integer DEFAULT 0 NOT NULL,
    first_seen_at timestamp with time zone NOT NULL,
    last_seen_at timestamp with time zone NOT NULL,
    applied_at timestamp with time zone,
    notes text,
    parse_state character varying(16) DEFAULT 'needs_review'::character varying NOT NULL,
    CONSTRAINT ck_applications_parse_state CHECK (((parse_state)::text = ANY ((ARRAY['parsed'::character varying, 'partial'::character varying, 'needs_review'::character varying])::text[])))
);


--
-- Name: companies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.companies (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    normalized_key character varying(255) NOT NULL,
    aliases jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: manual_overrides; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.manual_overrides (
    id uuid NOT NULL,
    dedup_key character varying(512) NOT NULL,
    status character varying(32),
    company_name character varying(255),
    role character varying(512),
    notes text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: raw_event_dispositions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.raw_event_dispositions (
    raw_event_id uuid NOT NULL,
    application_id uuid,
    outcome character varying(16) NOT NULL,
    reason text,
    parser_version character varying(64) DEFAULT 'intent-candidate-v1'::character varying NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_raw_event_dispositions_outcome CHECK (((outcome)::text = ANY ((ARRAY['linked'::character varying, 'needs_review'::character varying, 'ignored'::character varying])::text[])))
);


--
-- Name: raw_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.raw_events (
    id uuid NOT NULL,
    client_event_id character varying(128) NOT NULL,
    url text NOT NULL,
    page_title text NOT NULL,
    referrer text,
    trigger_type character varying(32) NOT NULL,
    tab_id integer,
    nav_chain_id uuid,
    captured_at timestamp with time zone NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- Name: url_patterns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.url_patterns (
    id uuid NOT NULL,
    ats character varying(128) NOT NULL,
    kind character varying(32) DEFAULT 'job_posting'::character varying NOT NULL,
    url_regex text NOT NULL,
    title_regex text,
    priority integer DEFAULT 100 NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.alembic_version (version_num) VALUES ('0002_reviewable_events');


--
-- Data for Name: application_events; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('1f428213-0a81-4280-8d63-4630e7443872', '2bbc433f-f433-40aa-81f3-ce383d938526', 'ac6d2d11-240e-481e-8d2c-dfd1a918045f', 'viewed', 10, 'automatic', '2026-12-25 15:58:37.775+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('97d877ac-0c6e-4044-a352-a697bb34dc73', '3e9be1ea-0ede-4984-b4ea-383569173703', 'd16338b0-6970-46ff-b625-97b98e892c38', 'viewed', 10, 'automatic', '2026-12-25 15:58:40.961+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('ea62ac43-a637-4bed-bb14-04a656b1e177', '3e9be1ea-0ede-4984-b4ea-383569173703', '1008b737-1c5f-432d-8f8b-2ffa90512275', 'viewed', 10, 'automatic', '2026-12-25 15:58:49.095+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('cc9ec1d5-8c96-429c-bc1c-5b740c259677', '6f000619-0b73-41b4-96ba-925e512e4745', '2585d44a-1458-4d5c-b769-e3d30f34ebba', 'viewed', 10, 'automatic', '2026-12-25 15:58:52.432+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('a5d63eed-8c2c-4188-848c-850779e8e341', '6f000619-0b73-41b4-96ba-925e512e4745', 'f6279e58-b7fb-47a3-a6f7-c14b1c8f33d6', 'viewed', 10, 'automatic', '2026-12-25 15:58:55.668+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('2627e954-6f23-4e25-939d-604d0698302d', '16f060a2-6bb3-48e4-b8d0-5947be90132e', '3a848123-f13d-4371-9e64-6a030b3e5517', 'viewed', 10, 'automatic', '2026-12-25 15:58:57.175+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('b4964c07-019a-4da5-bc9c-907573531010', '16f060a2-6bb3-48e4-b8d0-5947be90132e', 'c8398dc6-6f59-400c-9b80-43ca94467a7a', 'viewed', 10, 'automatic', '2026-12-25 15:59:00.543+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('b87c0cae-ea4b-4bad-bc6f-032630ee0c41', 'b9738da1-deff-4552-8712-9f293c7b1e15', '27ffe772-7056-43ac-8a19-89e84b83ff55', 'viewed', 10, 'automatic', '2026-12-25 15:59:03.595+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('2ef296dc-f6d9-4c9f-88f1-3948db6dd3e2', 'b9738da1-deff-4552-8712-9f293c7b1e15', '90452d43-dcb8-44a9-983f-e9f0c0f456ec', 'viewed', 10, 'automatic', '2026-12-25 15:59:06.991+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('78930415-b554-4dbe-be79-ceaa395d2770', 'cb2801c8-26f8-472f-b6b9-3108ec0d0c06', '31724d57-b0ab-4ff8-a473-4c33ee4190c7', 'viewed', 10, 'automatic', '2026-12-25 15:59:09.712+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('253d0677-b570-481a-bfd9-56e13505431e', 'cb2801c8-26f8-472f-b6b9-3108ec0d0c06', '03ebc4c6-f8d1-4441-8bda-ca079bc15cc6', 'viewed', 10, 'automatic', '2026-12-25 15:59:17.308+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('c74e87de-771c-4017-ad4a-c370cf2527ab', 'cb2801c8-26f8-472f-b6b9-3108ec0d0c06', '6654092f-043c-4cba-ad53-3ee2efaeebf8', 'viewed', 10, 'automatic', '2026-12-25 15:59:18.224+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('db15f0b0-3e95-4bc7-bb6b-054d966d474b', '5041fb57-9bea-47ef-8078-4aa8b5c82465', '3e0e19f3-6384-4eeb-9cc5-39bb4746480d', 'viewed', 10, 'automatic', '2026-12-25 15:59:19.719+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('023fe324-971a-4a55-85ef-2bda84c5833e', '5041fb57-9bea-47ef-8078-4aa8b5c82465', 'd817f057-c68f-45b3-9bcf-b5242cf58484', 'viewed', 10, 'automatic', '2026-12-25 15:59:24.176+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('2dfb0338-c157-49d1-b84d-6e891856b4e3', 'b294851a-add9-466d-b59b-cbfc758d7461', 'bfb01da0-4c82-4e7d-aeff-35423963f1dc', 'viewed', 10, 'automatic', '2026-12-29 12:39:54.985+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('aa1e52c6-dbcc-42de-8b36-d02f3d106dd3', 'b294851a-add9-466d-b59b-cbfc758d7461', 'c12cefea-42fb-481d-abd2-53dd09d523bb', 'viewed', 10, 'automatic', '2026-12-29 12:40:07.545+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('00cc3d1e-e04d-418c-833a-f549fb22fca2', 'b9738da1-deff-4552-8712-9f293c7b1e15', '0f998220-3079-411a-8c11-d664e3c81dca', 'viewed', 10, 'automatic', '2026-12-29 12:40:09.114+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('f0407ff0-70cc-4e7f-839f-015e81b1f4b5', 'b9738da1-deff-4552-8712-9f293c7b1e15', '5716cfb3-7a17-4da1-a9ea-453acd0a36b0', 'viewed', 10, 'automatic', '2026-12-29 12:40:11.864+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('43289a7b-87a9-4a2a-9b42-46b90584c432', '22c92980-4549-439b-82b2-f81fd0395355', '8653373d-65dc-4133-bcd2-62c45006d8b6', 'viewed', 10, 'automatic', '2026-12-29 12:40:25.634+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('b76f0ad9-48b4-48cc-9698-33e5a10c1687', '22c92980-4549-439b-82b2-f81fd0395355', 'bb8dbac8-4ffa-42b4-9a8b-27f986631692', 'viewed', 10, 'automatic', '2026-12-29 12:40:28.495+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('d071a37f-0348-4e61-a97d-0de31adb4d1f', '22c92980-4549-439b-82b2-f81fd0395355', 'e81212b7-f503-4243-b695-0221b2d55ea3', 'viewed', 10, 'automatic', '2026-12-29 12:40:38.687+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('58874a71-11b3-421e-9264-3e9221d8ee05', 'ecd33e93-b07a-4b76-8664-d91f775f7e93', '36107c87-62c3-437a-8673-8bad8dd4a9e9', 'viewed', 10, 'automatic', '2026-12-29 12:40:41.197+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('bfca3228-41e3-422b-b434-f445e38bf064', 'e7f82289-2a6e-422d-90f6-451ba8aae26f', '1ce8ecab-35ef-45ac-b10d-6b81bea3d8ac', 'viewed', 10, 'automatic', '2026-12-29 12:40:50.102+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('594745ea-9440-4476-86f5-ad87582beb00', 'e7f82289-2a6e-422d-90f6-451ba8aae26f', '1719549a-19f7-4377-9029-b4cc1b8eb9de', 'viewed', 10, 'automatic', '2026-12-29 12:40:53.839+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('8cf53641-8387-4e09-8c93-c62be05a47a7', '9f80f257-ab14-4185-9014-427de6054c2e', 'bd267ba5-ba60-46fe-bd82-d3ec1ca9f131', 'viewed', 10, 'automatic', '2026-12-29 12:41:02.506+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('add1f3bd-0493-4a05-890a-d65b2cf7b1b6', '9f80f257-ab14-4185-9014-427de6054c2e', '20c31d99-29eb-420e-9680-9686a71e8e46', 'viewed', 10, 'automatic', '2026-12-29 12:41:05.455+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('704d798d-4a55-4f4a-bbe2-713d391202d3', 'bb9976ac-089b-4efb-bc03-b93fe46efdbe', '642de09a-678f-429f-b8f5-8eb3a5588afa', 'viewed', 10, 'automatic', '2026-12-29 12:41:14.473+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('a26a948b-f0b7-452f-a6c4-ca9562f4770a', '1ff35e05-acde-48c8-96a7-a33257b32eba', 'e310160c-f1e0-4e32-a3a1-b15edc5a72d6', 'viewed', 10, 'automatic', '2026-12-29 12:42:26.013+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('c749b486-68b8-403a-9343-2bc73c5bd2ef', '0030869e-e708-47fb-9359-fbca736d58f1', '6bdc3847-41eb-4ebc-b13d-2fcda0bb04e6', 'viewed', 10, 'automatic', '2026-12-29 12:43:17.339+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('cfdbd6fb-b169-4911-a86d-bda97add1ed8', 'd30e3e1f-8574-4560-b7a5-efcdd7256591', '6a8e8ae7-54eb-499f-b9ab-1ff9d62d38e4', 'viewed', 10, 'automatic', '2026-12-29 12:44:24.01+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('5afb3896-4a57-4fb7-92a2-70d77bfb17b9', 'd30e3e1f-8574-4560-b7a5-efcdd7256591', '17adfd6c-e25e-4e79-a58c-50e61da2b1d9', 'viewed', 10, 'automatic', '2026-12-29 12:44:52.271+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('9b23df19-04ff-4340-a1a6-733fe3bae094', '9f2a8cce-18c4-4ea3-80c9-39fd34a4d190', '1caffe85-cd89-43f4-8dfc-a1de7874cf14', 'viewed', 10, 'automatic', '2026-12-29 18:44:17.53+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('dc76d71f-9901-488f-9a5e-e7cca6129d74', 'df43f5bd-8574-4fb2-988a-30d7ac26a6a1', '360ba07d-c324-4781-8ebc-d344f72e39ee', 'viewed', 10, 'automatic', '2026-12-29 18:44:42.554+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('2656955b-2fca-4b50-8ef3-341c952a28bb', '40312125-2c7d-48ff-8623-f90f90d2de54', '55e2644c-2f4f-4256-8404-881e25704c1a', 'viewed', 10, 'automatic', '2026-12-29 18:45:08.919+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('4f426595-3b3f-43d4-ac0e-71d8f40fa236', 'ccdbb33f-6ded-4881-a8fc-eeb2b351fa56', 'c503c7e4-ea9b-49bc-84c7-d1c8e7949980', 'viewed', 10, 'automatic', '2026-12-29 18:53:29.73+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('a7d105ac-f33b-4991-91c2-65d32fb32610', 'f1e889eb-e3f5-45f1-9af6-809135f0798e', 'e1545ff7-281f-4d0d-9f51-fe6b164b8aae', 'viewed', 10, 'automatic', '2026-12-29 18:53:40.701+00');
INSERT INTO public.application_events (id, application_id, raw_event_id, status, confidence, source, occurred_at) VALUES ('7f5db421-5b40-4cfc-9acd-b83cac4d21f6', 'd7dee0ca-a7bb-49ab-a333-f52e6e837846', 'b63b2391-4aa6-4f5e-b5db-3190081f2848', 'viewed', 10, 'automatic', '2026-12-29 18:53:55.199+00');


--
-- Data for Name: applications; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('3e9be1ea-0ede-4984-b4ea-383569173703', 'indeed:bc804995501a53de', NULL, NULL, NULL, 'indeed', 'bc804995501a53de', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=bc804995501a53de', 'viewed', 'automatic', 10, '2026-12-25 15:58:40.961+00', '2026-12-25 15:58:49.095+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('2bbc433f-f433-40aa-81f3-ce383d938526', 'indeed:d9b89f7fc353fc49', NULL, NULL, NULL, 'indeed', 'd9b89f7fc353fc49', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=d9b89f7fc353fc49', 'viewed', 'automatic', 10, '2026-12-25 15:58:37.775+00', '2026-12-25 15:58:37.775+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('6f000619-0b73-41b4-96ba-925e512e4745', 'indeed:74de79d7e51ac3d6', NULL, NULL, NULL, 'indeed', '74de79d7e51ac3d6', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=74de79d7e51ac3d6', 'viewed', 'automatic', 10, '2026-12-25 15:58:52.432+00', '2026-12-25 15:58:55.668+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('16f060a2-6bb3-48e4-b8d0-5947be90132e', 'indeed:d88c2338bdc6d1fe', NULL, NULL, NULL, 'indeed', 'd88c2338bdc6d1fe', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=d88c2338bdc6d1fe', 'viewed', 'automatic', 10, '2026-12-25 15:58:57.175+00', '2026-12-25 15:59:00.543+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('df43f5bd-8574-4fb2-988a-30d7ac26a6a1', 'naukri:291226500547', NULL, 'Bharat Electronics (BEL)', 'Trainee Engineer-I', 'naukri', '291226500547', 'https://www.naukri.com/job-listings-trainee-engineer-i-bharat-electronics-limited-kolkata-mumbai-new-delhi-hyderabad-pune-chennai-bengaluru-0-to-5-years-291226500547?src=seo_srp&sid=17985698412344219&xp=4&px=1', 'viewed', 'automatic', 10, '2026-12-29 18:44:42.554+00', '2026-12-29 18:44:42.554+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('cb2801c8-26f8-472f-b6b9-3108ec0d0c06', 'indeed:7a6e35974a97d2a5', NULL, NULL, NULL, 'indeed', '7a6e35974a97d2a5', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7a6e35974a97d2a5', 'viewed', 'automatic', 10, '2026-12-25 15:59:09.712+00', '2026-12-25 15:59:18.224+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('5041fb57-9bea-47ef-8078-4aa8b5c82465', 'indeed:10e485bc73f2aa3c', NULL, NULL, NULL, 'indeed', '10e485bc73f2aa3c', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=10e485bc73f2aa3c', 'viewed', 'automatic', 10, '2026-12-25 15:59:19.719+00', '2026-12-25 15:59:24.176+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('b294851a-add9-466d-b59b-cbfc758d7461', 'indeed:7f34a267c66ac81f', NULL, NULL, NULL, 'indeed', '7f34a267c66ac81f', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7f34a267c66ac81f', 'viewed', 'automatic', 10, '2026-12-29 12:39:54.985+00', '2026-12-29 12:40:07.545+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('b9738da1-deff-4552-8712-9f293c7b1e15', 'indeed:259a30ff5883d14c', NULL, NULL, NULL, 'indeed', '259a30ff5883d14c', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=259a30ff5883d14c', 'viewed', 'automatic', 10, '2026-12-25 15:59:03.595+00', '2026-12-29 12:40:11.864+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('22c92980-4549-439b-82b2-f81fd0395355', 'indeed:7369530d8248640e', NULL, 'Mithi Software Technologies', 'IT Sales & Marketing Executive', 'indeed', '7369530d8248640e', 'https://in.indeed.com/rc/clk?jk=7369530d8248640e&bb=yasQaCsuy33zmWStEby9Mib7urv-jb1nQ5y-qLCM44YtIhWYmH0Rg1lX8BLMsVfopZ_5thZjYly6H-evcbqCEmuCbBQ-cWQctC2ZBBvOxLTd6uR9e8rsXjA258okpu4KjmHXWrV_Pws%3D&xkcb=SoCE67M2agyNr4zNyp0IbzkdCdPP&fccid=828c2cb644fefedd&cmp=Mithi-Software-Technologies-Pvt.-Ltd&ti=IT+Executive&vjs=3', 'viewed', 'automatic', 10, '2026-12-29 12:40:25.634+00', '2026-12-29 12:40:38.687+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('ecd33e93-b07a-4b76-8664-d91f775f7e93', 'indeed:622234ee7847e066', NULL, NULL, NULL, 'indeed', '622234ee7847e066', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=622234ee7847e066', 'viewed', 'automatic', 10, '2026-12-29 12:40:41.197+00', '2026-12-29 12:40:41.197+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('e7f82289-2a6e-422d-90f6-451ba8aae26f', 'indeed:ffba26ca9fd39ed9', NULL, 'Jupitize Consulting', 'Hiring for Voice/Chat/Email', 'indeed', 'ffba26ca9fd39ed9', 'https://in.indeed.com/rc/clk?jk=ffba26ca9fd39ed9&bb=yasQaCsuy33zmWStEby9MnibADNx1aDIlQkRhlm6k1Zc7a7W_ua-Q6pVETSXJoazAZVpoUKlnrzbRrUTNKJuXjRmtexDAgVVdZriDByxbfVV_t3ZkjMAycp4MWbJUygb5KLz_RefgN0%3D&xkcb=SoC-67M2agyNr4zNyp0ObzkdCdPP&fccid=90db4770b342551d&cmp=Jupitize-Consulting&ti=Hiring+For+Voice%2Fchat%2Femail&vjs=3', 'viewed', 'automatic', 10, '2026-12-29 12:40:50.102+00', '2026-12-29 12:40:53.839+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('9f80f257-ab14-4185-9014-427de6054c2e', 'indeed:4799a9a9b54f9cef', NULL, 'Sekel Tech', 'Customer Success Associate - Growth', 'indeed', '4799a9a9b54f9cef', 'https://in.indeed.com/rc/clk?jk=4799a9a9b54f9cef&bb=yasQaCsuy33zmWStEby9MpX7VCST3-ydd7i9_ciXuIoRDgutMAnmG1Ee48ocew-D1nmQYrSvzyFjaRody2OqACHVyW9yvOlj2XJYMQbngpzL6S9IjKkdDymjX7HpgCM_CKnJA2jzE-c%3D&xkcb=SoAj67M2agyNr4zNyp0NbzkdCdPP&fccid=5f3c431e98aeb1c8&cmp=Sekel-Tech&ti=Customer+Success+Manager&vjs=3', 'viewed', 'automatic', 10, '2026-12-29 12:41:02.506+00', '2026-12-29 12:41:05.455+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('bb9976ac-089b-4efb-bc03-b93fe46efdbe', 'indeed:b58c7d90467af0d6', NULL, 'Collective AEC', 'Business Development Representative', 'indeed', 'b58c7d90467af0d6', 'https://in.indeed.com/rc/clk?jk=b58c7d90467af0d6&bb=yasQaCsuy33zmWStEby9Mnft1ITXop2cHHIEeTyHfeQM9K3U-U44KSGN2WSsBXOvBMNPxRnc2LRO2m7QKhH4a4KuzKDsh-oHlxtWKd6_m-j1HVrH23i0FS7ldMnf67vm2Rs9G2h7W7U%3D&xkcb=SoDK67M2agyNr4zNyp0CbzkdCdPP&fccid=dee3da96e0c1c447&cmp=collective-aec&ti=Business+Development+Representative&vjs=3', 'viewed', 'automatic', 10, '2026-12-29 12:41:14.473+00', '2026-12-29 12:41:14.473+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('1ff35e05-acde-48c8-96a7-a33257b32eba', 'rooster:714', NULL, 'Hex Wireless Pvt Ltd', 'Software Developer', 'rooster', '714', 'https://rooster.jobs/jobs/714', 'viewed', 'automatic', 10, '2026-12-29 12:42:26.013+00', '2026-12-29 12:42:26.013+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('0030869e-e708-47fb-9359-fbca736d58f1', 'naukri:291226015436', NULL, 'Tech Mahindra', 'Business Analyst/Project Manager', 'naukri', '291226015436', 'https://www.naukri.com/job-listings-business-analyst-project-manager-tech-mahindra-hyderabad-pune-bengaluru-8-to-13-years-291226015436?src=seo_srp&sid=17985481803803882&xp=2&px=1', 'viewed', 'automatic', 10, '2026-12-29 12:43:17.339+00', '2026-12-29 12:43:17.339+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('d30e3e1f-8574-4560-b7a5-efcdd7256591', 'naukri:170926500635', NULL, 'Fractal Analytics', 'Gen AI Engineer', 'naukri', '170926500635', 'https://www.naukri.com/job-listings-gen-ai-engineer-fractal-analytics-ltd-pune-1-to-5-years-170926500635?src=cluster&sid=17985481803803882_6&xp=3&px=1', 'viewed', 'automatic', 10, '2026-12-29 12:44:24.01+00', '2026-12-29 12:44:52.271+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('9f2a8cce-18c4-4ea3-80c9-39fd34a4d190', 'naukri:291226501525', NULL, 'Clover Infotech', 'Angular Developer', 'naukri', '291226501525', 'https://www.naukri.com/job-listings-angular-developer-clover-infotech-pvt-ltd-mumbai-hyderabad-new-delhi-pune-chennai-gurugram-bengaluru-0-to-5-years-291226501525?src=seo_srp&sid=17985698412344219&xp=1&px=1', 'viewed', 'automatic', 10, '2026-12-29 18:44:17.53+00', '2026-12-29 18:44:17.53+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('40312125-2c7d-48ff-8623-f90f90d2de54', 'naukri:281226012553', NULL, 'Vidushi Infotech', 'Ai Ml Engineer', 'naukri', '281226012553', 'https://www.naukri.com/job-listings-ai-ml-engineer-vidushi-infotech-pune-0-to-1-years-281226012553?src=seo_srp&sid=17985698412344219&xp=7&px=1', 'viewed', 'automatic', 10, '2026-12-29 18:45:08.919+00', '2026-12-29 18:45:08.919+00', NULL, NULL, 'parsed');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('ccdbb33f-6ded-4881-a8fc-eeb2b351fa56', 'indeed:28a93c72f149a490', NULL, NULL, NULL, 'indeed', '28a93c72f149a490', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=28a93c72f149a490', 'viewed', 'automatic', 10, '2026-12-29 18:53:29.73+00', '2026-12-29 18:53:29.73+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('f1e889eb-e3f5-45f1-9af6-809135f0798e', 'indeed:d79c79956e9c4d3a', NULL, NULL, NULL, 'indeed', 'd79c79956e9c4d3a', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=d79c79956e9c4d3a', 'viewed', 'automatic', 10, '2026-12-29 18:53:40.701+00', '2026-12-29 18:53:40.701+00', NULL, NULL, 'partial');
INSERT INTO public.applications (id, dedup_key, company_id, company_name, role, ats, external_id, url, status, status_source, confidence, first_seen_at, last_seen_at, applied_at, notes, parse_state) VALUES ('d7dee0ca-a7bb-49ab-a333-f52e6e837846', 'indeed:bd92c6ec3815632e', NULL, NULL, NULL, 'indeed', 'bd92c6ec3815632e', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=bd92c6ec3815632e', 'viewed', 'automatic', 10, '2026-12-29 18:53:55.199+00', '2026-12-29 18:53:55.199+00', NULL, NULL, 'partial');


--
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: manual_overrides; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: raw_event_dispositions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.raw_event_dispositions (raw_event_id, application_id, outcome, reason, parser_version, updated_at) VALUES ('d08b55fe-0c38-4468-b5d5-a4536f3a8b68', NULL, 'needs_review', 'Captured Apply intent, but no reliable job identity or metadata was parsed.', 'intent-candidate-v1', '2026-12-29 20:28:11.310534+00');
INSERT INTO public.raw_event_dispositions (raw_event_id, application_id, outcome, reason, parser_version, updated_at) VALUES ('db9ec855-43ef-48c3-a5b5-3487b6d7c8a8', NULL, 'needs_review', 'Captured Apply intent, but no reliable job identity or metadata was parsed.', 'intent-candidate-v1', '2026-12-29 20:28:40.089222+00');
INSERT INTO public.raw_event_dispositions (raw_event_id, application_id, outcome, reason, parser_version, updated_at) VALUES ('5fd48cf7-605e-44e2-a50f-0538cdbf6edf', NULL, 'needs_review', 'Captured Apply intent, but no reliable job identity or metadata was parsed.', 'intent-candidate-v1', '2026-12-29 20:29:20.490427+00');
INSERT INTO public.raw_event_dispositions (raw_event_id, application_id, outcome, reason, parser_version, updated_at) VALUES ('c452334a-ebeb-4ffd-bd5c-7ebec50e8dec', NULL, 'needs_review', 'Captured Apply intent, but no reliable job identity or metadata was parsed.', 'intent-candidate-v1', '2026-12-29 20:30:04.644386+00');


--
-- Data for Name: raw_events; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('ac6d2d11-240e-481e-8d2c-dfd1a918045f', 'c21e6768-6f1b-4546-8b23-449f98052672', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=d9b89f7fc353fc49', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '50a12e63-75e2-4279-b5cd-c53fbf1eb871', '2026-12-25 15:58:37.775+00', '2026-12-25 15:58:38.129267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('d16338b0-6970-46ff-b625-97b98e892c38', '7290f4dc-1db4-471a-aeeb-d1431daab211', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=bc804995501a53de', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '786b924c-8a1f-45a8-a6de-87000f3758a6', '2026-12-25 15:58:40.961+00', '2026-12-25 15:58:41.071852+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('1008b737-1c5f-432d-8f8b-2ffa90512275', '80ea6a03-39ba-4fff-92ef-e5324f83bb79', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=bc804995501a53de', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'af3ab156-46cd-40f1-be5e-83a9c9f8e27a', '2026-12-25 15:58:49.095+00', '2026-12-25 15:58:49.116332+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('2585d44a-1458-4d5c-b769-e3d30f34ebba', 'da595bee-dc21-423e-b68e-6cf0079e592f', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=74de79d7e51ac3d6', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'fa94ef9c-db99-42ab-91fa-2fe827435cea', '2026-12-25 15:58:52.432+00', '2026-12-25 15:58:52.520956+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('f6279e58-b7fb-47a3-a6f7-c14b1c8f33d6', '22cd77a4-e743-43ef-a41a-9efa4be64959', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=74de79d7e51ac3d6', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '3f6fe350-f840-45d7-8fa0-7ede8ca55cff', '2026-12-25 15:58:55.668+00', '2026-12-25 15:58:55.753837+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('3a848123-f13d-4371-9e64-6a030b3e5517', 'e28b7be8-ccc7-4eb9-80ac-68d258962082', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=d88c2338bdc6d1fe', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '91e2b8f2-8eeb-403c-9ab6-570b7846009d', '2026-12-25 15:58:57.175+00', '2026-12-25 15:58:57.287233+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('c8398dc6-6f59-400c-9b80-43ca94467a7a', '5ae31f89-3121-4c18-85ea-5fe7859af178', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=d88c2338bdc6d1fe', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'f3fa0c9b-214f-47e1-8140-d7dc15aa83fc', '2026-12-25 15:59:00.543+00', '2026-12-25 15:59:00.557542+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('27ffe772-7056-43ac-8a19-89e84b83ff55', '89b63648-97db-456b-bc41-9df69f4913bd', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=259a30ff5883d14c', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '7dee431f-304e-45e5-9608-fd9f8ebcd02e', '2026-12-25 15:59:03.595+00', '2026-12-25 15:59:03.685724+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('90452d43-dcb8-44a9-983f-e9f0c0f456ec', '06628b39-9a09-4f48-b012-c550b4af942f', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=259a30ff5883d14c', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '5294af94-bb13-4d6e-9297-dc5a877e4a33', '2026-12-25 15:59:06.991+00', '2026-12-25 15:59:07.005438+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('31724d57-b0ab-4ff8-a473-4c33ee4190c7', 'a9317112-e69a-44ac-a83b-35cf277a4c95', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7a6e35974a97d2a5', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '7c21e91b-498d-4eb2-92ae-981e2bcac54b', '2026-12-25 15:59:09.712+00', '2026-12-25 15:59:09.882181+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('03ebc4c6-f8d1-4441-8bda-ca079bc15cc6', 'ae531d2c-04ff-4615-87a6-240eafdee462', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7a6e35974a97d2a5', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, '8cb114d4-16f4-4c8e-8c04-9a9abbdeba96', '2026-12-25 15:59:17.308+00', '2026-12-25 15:59:17.326207+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('6654092f-043c-4cba-ad53-3ee2efaeebf8', '3baa9dda-599a-4b5f-a06e-bce60fc698cb', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7a6e35974a97d2a5', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'c6cc36d9-bfb1-4bf4-a0a5-9cb2e6705e73', '2026-12-25 15:59:18.224+00', '2026-12-25 15:59:18.232903+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('3e0e19f3-6384-4eeb-9cc5-39bb4746480d', 'fcdb60c3-48c9-486c-a23f-3440d9cdd40c', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=10e485bc73f2aa3c', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'a2e8936b-50ec-47a7-8e9c-bea015369d7c', '2026-12-25 15:59:19.719+00', '2026-12-25 15:59:19.776417+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('d817f057-c68f-45b3-9bcf-b5242cf58484', '482b33bc-8a8b-4caf-9011-e25bac59ce2f', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=10e485bc73f2aa3c', '13,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526470854, 'b4259f98-f390-4b37-b28e-c4e42258bc0f', '2026-12-25 15:59:24.176+00', '2026-12-25 15:59:24.194663+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('acb52db3-0053-434f-8a7f-1ca5c2708bca', 'db369fa6-f045-4135-9dd7-9e2b1f084a14', 'https://apna.co/job/pune/linux-administrator-278944879', 'Linux Administrator in The HR Element, Council Hall (Police Commissioner Office), Pune | apna.co', NULL, 'intent_click', 1526470901, 'dde85862-0596-4280-84b4-c84d0e0e7f9c', '2026-12-25 16:15:02.34+00', '2026-12-25 16:15:02.434929+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('69edd3f9-d1f4-4649-a415-365ad157d3ba', '7a560bd7-90d4-4620-a03a-179c5192a384', 'https://apna.co/job/pune/linux-administrator-278944879?user_auth=phone_number', 'Linux Administrator in The HR Element, Council Hall (Police Commissioner Office), Pune | apna.co', NULL, 'intent_click', 1526470901, 'fa3cadc7-5779-417d-a35b-6ccd82f4f74b', '2026-12-25 16:15:03.872+00', '2026-12-25 16:15:03.897596+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('d2b249ad-7b54-4b98-b07d-798c1ee7f26a', '04d0840f-dd86-4cf8-ad48-fc40a31d29e9', 'https://apna.co/job/pune/linux-administrator-278944879', 'Linux Administrator in The HR Element, Council Hall (Police Commissioner Office), Pune | apna.co', NULL, 'intent_click', 1526470901, 'd8fc1b6b-057e-4236-b65c-71901a1a6a6e', '2026-12-25 16:15:07.8+00', '2026-12-25 16:15:09.781792+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('56b7adaf-8036-4668-8bb8-7b8edd393072', '77bd60f0-a951-4e0b-8e9a-18c870a41ef6', 'https://apna.co/job/pune/delivery-associate-101493319', 'Delivery Associate in Swiggy, Deccan Gymkhana, Pune | apna.co', NULL, 'intent_click', 1526470904, '15f35c65-1430-42c3-89b9-1921b05d89c8', '2026-12-25 16:15:14.412+00', '2026-12-25 16:15:14.430826+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('ed36dedc-9509-4d96-a34a-b11e1bf775c8', '28b815b2-3743-4520-be70-910a4c6a108a', 'https://apna.co/job/pune/delivery-associate-101493319?user_auth=phone_number', 'Delivery Associate in Swiggy, Deccan Gymkhana, Pune | apna.co', NULL, 'intent_click', 1526470904, 'c8adff52-c31a-4107-9a8b-c8f68c8f2c37', '2026-12-25 16:15:16.325+00', '2026-12-25 16:15:19.884632+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('807ad8ba-8018-4932-88bd-4c3ad1a3d73a', 'be3f6df8-9cf6-4154-9f15-50f2c21d061c', 'https://www.workindia.in/jobs/assembly_fitter-talawade-pune-12305522/', 'SAP BLOWTEK MACHINERY company has vacancy of Assembly Fitter in Talawade, pune', NULL, 'intent_click', 1526470881, '815c7932-82d8-43ce-8911-b50e050a4e77', '2026-12-25 16:15:29.074+00', '2026-12-25 16:15:29.248365+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('98a04337-8106-485c-95ed-2bef6ebee63b', '91c7442f-62c7-479b-ba6d-28e9daa296a5', 'https://www.workindia.in/jobs/assembly_fitter-talawade-pune-12305522/', 'SAP BLOWTEK MACHINERY company has vacancy of Assembly Fitter in Talawade, pune', NULL, 'intent_click', 1526470881, '56d03173-cad4-4945-8a3d-4de7412f7848', '2026-12-25 16:15:36.704+00', '2026-12-25 16:15:37.526042+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('4d8ec3a3-52f3-4e09-b23d-8dd639b080f4', '53e12977-a62e-41fb-979a-e2aa9fd46f88', 'https://www.google.com/search?q=wagyu+meat+types+and+what+itis&rlz=1C1GCEA_enIN1138IN1138&oq=wagyu+meat+types+and+what+itis&gs_lcrp=EgZjaHJvbWUyBggAEEUYOTIJCAEQIRgKGKABMgkIAhAhGAoYoAEyBwgDECEYjwIyBwgEECEYjwLSAQkxMDY2NGowajeoAgCwAgA&sourceid=chrome&source=chrome.ob&ie=UTF-8', 'wagyu meat types and what itis - Google Search', NULL, 'intent_click', 1526470943, 'd729fd12-f398-4b67-b50a-7ab02be69b54', '2026-12-28 09:59:04.137+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('c50277ee-9631-461d-b586-1ef7cbdc7375', '9f1a4939-1bfd-4edb-9c6d-73b0e4889eed', 'https://www.google.com/search?q=wagyu+meat+types+and+what+itis&rlz=1C1GCEA_enIN1138IN1138&oq=wagyu+meat+types+and+what+itis&gs_lcrp=EgZjaHJvbWUyBggAEEUYOTIJCAEQIRgKGKABMgkIAhAhGAoYoAEyBwgDECEYjwIyBwgEECEYjwLSAQkxMDY2NGowajeoAgCwAgA&sourceid=chrome&source=chrome.ob&ie=UTF-8', 'wagyu meat types and what itis - Google Search', NULL, 'intent_click', 1526470943, '44ef2e31-9aa1-4c49-962c-097a8fcd35a4', '2026-12-28 09:59:05.871+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('0c0ac6a5-bdbe-482a-9200-492703517ff2', '8961cb46-7084-432f-89db-229aaa553ab6', 'https://www.google.com/search?q=wagyu+meat+types+and+what+itis&rlz=1C1GCEA_enIN1138IN1138&oq=wagyu+meat+types+and+what+itis&gs_lcrp=EgZjaHJvbWUyBggAEEUYOTIJCAEQIRgKGKABMgkIAhAhGAoYoAEyBwgDECEYjwIyBwgEECEYjwLSAQkxMDY2NGowajeoAgCwAgA&sourceid=chrome&source=chrome.ob&ie=UTF-8', 'wagyu meat types and what itis - Google Search', NULL, 'intent_click', 1526470943, '21e2ac27-d772-4a78-94f3-c1bd42ba0127', '2026-12-28 09:59:07.895+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('bbf8edf8-7e87-4d6a-b2a9-54226c9dbafd', 'c31cc3f4-5757-496c-aa2f-f4140ae49282', 'https://www.google.com/search?q=wagyu+meat+types+and+what+itis&rlz=1C1GCEA_enIN1138IN1138&oq=wagyu+meat+types+and+what+itis&gs_lcrp=EgZjaHJvbWUyBggAEEUYOTIJCAEQIRgKGKABMgkIAhAhGAoYoAEyBwgDECEYjwIyBwgEECEYjwLSAQkxMDY2NGowajeoAgCwAgA&sourceid=chrome&source=chrome.ob&ie=UTF-8', 'wagyu meat types and what itis - Google Search', NULL, 'intent_click', 1526470943, '8e63d9b7-7590-4725-a07a-67b004e664bc', '2026-12-28 09:59:15.934+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('67e9e5ab-247a-40b6-93d8-32de4dc72576', '18e19fca-c999-466a-8ff9-4a2b1bc509b4', 'https://www.naukri.com/jobs-in-pune', 'Jobs In Pune - 60287 Job Vacancies In Pune December 2026 - Naukri.com', NULL, 'intent_click', 1526471479, 'be896a50-b05f-4df1-b8fc-361bdac00519', '2026-12-29 12:43:35.542+00', '2026-12-29 12:43:35.557233+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('54a86477-8b2f-45de-b90d-0ed4becd1b35', 'd21cfff2-74d5-4036-8a13-99f12f0f58bb', 'https://player.vidgold.net/embed/tv/224377/1/1?showNextEpisode=true&primarycolor=c99a2e&secondarycolor=0a0708&icon=outline&iconsize=1.25', 'Movie & TV embed player — embed any title by TMDB id | VidGold', NULL, 'intent_click', 1526470963, 'd653edd4-2a7b-4bb4-aed3-4f8b8bf5e84d', '2026-12-28 16:27:41.145+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('271c936e-d7eb-477b-81cd-afd5507c24ba', '55a3d0b8-659d-463b-a89f-ea7b034d15d2', 'https://www.youtube.com/watch?v=LiZLoz_RRGc', 'Will Pragg, Arjun Win Gold? | Day 3 | FIDE World Rapid & Blitz - YouTube', NULL, 'intent_click', 1526470992, '4eb21f41-b2a6-4930-8086-9979ee55dbf0', '2026-12-28 16:32:36.579+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('015c57b7-577e-4d37-9a3b-c425e4cab895', 'fed18290-ba33-4358-86b0-7067b3aafd25', 'https://www.linkedin.com/feed/foryou/', 'Feed | LinkedIn', NULL, 'intent_click', 1526471397, 'c146189f-3dd8-4f24-973a-848d2e81360f', '2026-12-29 10:16:24.226+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('e435a67d-465e-4ebc-992c-4a8d960b266c', '7122bc33-0f20-4a8f-affb-c4889f0b0736', 'https://www.linkedin.com/feed/foryou/', 'Feed | LinkedIn', NULL, 'intent_click', 1526471397, 'd7627765-6d0e-4373-84b0-c277a6a8f91c', '2026-12-29 10:16:58.703+00', '2026-12-29 12:39:28.238267+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('4a7ae5d7-7d50-4cea-a3e0-4a76d2b2fc4d', '76d4d469-dcba-4194-ba72-c22d08b6324d', 'https://www.google.com/search?q=jobs&rlz=1C1GCEA_enIN1138IN1138&oq=jobs&gs_lcrp=EgZjaHJvbWUqBggAEEUYOzIGCAAQRRg7Mg0IARAAGJIDGIAEGIoFMg0IAhAAGJIDGIAEGIoFMgoIAxAAGLEDGIAEMgoIBBAAGLEDGIAEMg0IBRAAGIMBGLEDGIAEMgYIBhBFGEEyBggHEEUYQdIBCDEzMjNqMGo3qAIAsAIA&sourceid=chrome&source=chrome.ob&ie=UTF-8&jbr=sep:0', 'jobs - Google Search', NULL, 'intent_click', 1526471450, '3d2ad2aa-f833-419f-9e50-bc208bcf5858', '2026-12-29 12:39:42.032+00', '2026-12-29 12:39:42.057483+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('bfb01da0-4c82-4e7d-aeff-35423963f1dc', '70af274a-8d09-4e1c-b1a0-2e7955d5895e', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7f34a267c66ac81f', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, 'fba1a88d-6ae7-45f4-ae56-451bdb1f1efb', '2026-12-29 12:39:54.985+00', '2026-12-29 12:39:55.296628+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('c12cefea-42fb-481d-abd2-53dd09d523bb', '9c82aafa-20dc-4659-98bd-7a29ba5e8e7a', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7f34a267c66ac81f', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, '34a8a030-7b43-4123-96f1-f80d8c7ccf22', '2026-12-29 12:40:07.545+00', '2026-12-29 12:40:07.57442+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('0f998220-3079-411a-8c11-d664e3c81dca', '4621e6ae-4a8b-4202-8714-3e9c6f6fab89', 'https://in.indeed.com/rc/clk?jk=259a30ff5883d14c&bb=yasQaCsuy33zmWStEby9MvnWBVyxsC6UgOu7EKwzUU3oSfA9viWp6quieeNAo4QJ5E-vBJf6aWWchUhqDDW78Z1jQijOA_1y64kWJhI7VbAY55o5ySPcYxancRXBH32M4XAVTsUTMbA%3D&xkcb=SoAw67M2agyNr4zNyp0JbzkdCdPP&fccid=523f625c24ae6a56&cmp=G--Source-Technologies-LLC.&ti=Customer+Success+Manager&vjs=3', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7f34a267c66ac81f', 'intent_click', 1526471450, '0416a3b0-6eeb-4f16-b3b2-8b4c8c534b8e', '2026-12-29 12:40:09.114+00', '2026-12-29 12:40:09.133331+00', '{"job_title": "Customer Success Executive", "company_name": "G-Source Technologies LLC."}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('5716cfb3-7a17-4da1-a9ea-453acd0a36b0', 'ecb62cc4-b707-472e-9b94-dc74705154c4', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=259a30ff5883d14c', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, '7da3f839-6192-42d7-80ac-77c8fe60bb6b', '2026-12-29 12:40:11.864+00', '2026-12-29 12:40:11.980965+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('8653373d-65dc-4133-bcd2-62c45006d8b6', '18276d4d-962d-4a8a-8717-de95c14cda91', 'https://in.indeed.com/rc/clk?jk=7369530d8248640e&bb=yasQaCsuy33zmWStEby9Mib7urv-jb1nQ5y-qLCM44YtIhWYmH0Rg1lX8BLMsVfopZ_5thZjYly6H-evcbqCEmuCbBQ-cWQctC2ZBBvOxLTd6uR9e8rsXjA258okpu4KjmHXWrV_Pws%3D&xkcb=SoCE67M2agyNr4zNyp0IbzkdCdPP&fccid=828c2cb644fefedd&cmp=Mithi-Software-Technologies-Pvt.-Ltd&ti=IT+Executive&vjs=3', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=259a30ff5883d14c', 'intent_click', 1526471450, '55f8a0df-e8fe-4f0a-97a6-60487837beaa', '2026-12-29 12:40:25.634+00', '2026-12-29 12:40:25.693489+00', '{"job_title": "IT Sales & Marketing Executive", "company_name": "Mithi Software Technologies"}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('bb8dbac8-4ffa-42b4-9a8b-27f986631692', 'a1d2f119-4fb9-4b4f-af06-c1c53f389e1a', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7369530d8248640e', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, 'd7f4408a-cdc5-44a3-b31c-c6d1b1c55833', '2026-12-29 12:40:28.495+00', '2026-12-29 12:40:28.673936+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('e81212b7-f503-4243-b695-0221b2d55ea3', '8a27f8f8-d984-4479-a5a4-0b02f135b16d', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=7369530d8248640e', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, '52c41753-ebff-44f9-97b8-abe7fc6021ad', '2026-12-29 12:40:38.687+00', '2026-12-29 12:40:38.714495+00', '{"job_title": "Key Accounts Manager – IT Services", "company_name": "Techknomatic Services Private Limited"}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('36107c87-62c3-437a-8673-8bad8dd4a9e9', 'ffdfee8e-8af0-46bc-bb2d-1630393713dc', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=622234ee7847e066', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, 'f6a18977-5d7a-4908-83cb-3b4ea62f5776', '2026-12-29 12:40:41.197+00', '2026-12-29 12:40:41.463263+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('1ce8ecab-35ef-45ac-b10d-6b81bea3d8ac', 'a45780e3-7168-4dee-a60a-2451c4b2932c', 'https://in.indeed.com/rc/clk?jk=ffba26ca9fd39ed9&bb=yasQaCsuy33zmWStEby9MnibADNx1aDIlQkRhlm6k1Zc7a7W_ua-Q6pVETSXJoazAZVpoUKlnrzbRrUTNKJuXjRmtexDAgVVdZriDByxbfVV_t3ZkjMAycp4MWbJUygb5KLz_RefgN0%3D&xkcb=SoC-67M2agyNr4zNyp0ObzkdCdPP&fccid=90db4770b342551d&cmp=Jupitize-Consulting&ti=Hiring+For+Voice%2Fchat%2Femail&vjs=3', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=622234ee7847e066', 'intent_click', 1526471450, '97087bb8-54d7-4f58-9b25-74343ee3bdbd', '2026-12-29 12:40:50.102+00', '2026-12-29 12:40:50.168348+00', '{"job_title": "Hiring for Voice/Chat/Email", "company_name": "Jupitize Consulting"}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('1719549a-19f7-4377-9029-b4cc1b8eb9de', 'f65e2098-f555-48b3-9384-ae68eef4592b', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=ffba26ca9fd39ed9', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, 'd462c03c-d08e-49d9-8c3d-ae5acd9d3df5', '2026-12-29 12:40:53.839+00', '2026-12-29 12:40:53.853776+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('bd267ba5-ba60-46fe-bd82-d3ec1ca9f131', '71ea4690-6497-46b6-8bc9-791bd4ea3cc9', 'https://in.indeed.com/rc/clk?jk=4799a9a9b54f9cef&bb=yasQaCsuy33zmWStEby9MpX7VCST3-ydd7i9_ciXuIoRDgutMAnmG1Ee48ocew-D1nmQYrSvzyFjaRody2OqACHVyW9yvOlj2XJYMQbngpzL6S9IjKkdDymjX7HpgCM_CKnJA2jzE-c%3D&xkcb=SoAj67M2agyNr4zNyp0NbzkdCdPP&fccid=5f3c431e98aeb1c8&cmp=Sekel-Tech&ti=Customer+Success+Manager&vjs=3', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=ffba26ca9fd39ed9', 'intent_click', 1526471450, '4a4c5863-ada0-4fd7-9d8c-f6285e80ae8f', '2026-12-29 12:41:02.506+00', '2026-12-29 12:41:02.577965+00', '{"job_title": "Customer Success Associate - Growth", "company_name": "Sekel Tech"}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('20c31d99-29eb-420e-9680-9686a71e8e46', '7bab0a24-0ada-4f8f-9250-3219465c60af', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=4799a9a9b54f9cef', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471450, '0f49a223-9756-432b-8b11-2600cd56565f', '2026-12-29 12:41:05.455+00', '2026-12-29 12:41:05.659223+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('642de09a-678f-429f-b8f5-8eb3a5588afa', '4032dcc4-4a2a-4e08-804f-09c0b53e441e', 'https://in.indeed.com/rc/clk?jk=b58c7d90467af0d6&bb=yasQaCsuy33zmWStEby9Mnft1ITXop2cHHIEeTyHfeQM9K3U-U44KSGN2WSsBXOvBMNPxRnc2LRO2m7QKhH4a4KuzKDsh-oHlxtWKd6_m-j1HVrH23i0FS7ldMnf67vm2Rs9G2h7W7U%3D&xkcb=SoDK67M2agyNr4zNyp0CbzkdCdPP&fccid=dee3da96e0c1c447&cmp=collective-aec&ti=Business+Development+Representative&vjs=3', '16,000 Job Vacancies in Pune, Maharashtra | Indeed', 'https://in.indeed.com/l-pune,-maharashtra-jobs.html?vjk=4799a9a9b54f9cef', 'intent_click', 1526471450, 'eac6037f-9ee6-4748-8780-634786e18d2d', '2026-12-29 12:41:14.473+00', '2026-12-29 12:41:14.59281+00', '{"job_title": "Business Development Representative", "company_name": "Collective AEC"}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('e310160c-f1e0-4e32-a3a1-b15edc5a72d6', '4f04620f-eec5-438e-b758-879c2c557c16', 'https://rooster.jobs/jobs/714', 'Hex Wireless Pvt Ltd | Software Developer', NULL, 'intent_click', 1526471480, 'b3ce8956-ec29-4601-89c6-7f1f4358f795', '2026-12-29 12:42:26.013+00', '2026-12-29 12:42:26.058675+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('6bdc3847-41eb-4ebc-b13d-2fcda0bb04e6', '277accb4-f227-4c62-ad90-4980f5907c15', 'https://www.naukri.com/job-listings-business-analyst-project-manager-tech-mahindra-hyderabad-pune-bengaluru-8-to-13-years-291226015436?src=seo_srp&sid=17985481803803882&xp=2&px=1', 'Business Analyst/Project Manager - Hyderabad,Bengaluru,Pune - Tech Mahindra - 8 to 13 years of experience', NULL, 'intent_click', 1526471491, '9d6adff6-286a-45cb-b5c5-8206c60bb939', '2026-12-29 12:43:17.339+00', '2026-12-29 12:43:17.366272+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('313aed8e-3fde-44df-a553-591b1093e4c1', 'd1750067-8fa9-4e09-befc-d05c19583fbd', 'https://www.naukri.com/jobs-in-pune', 'Jobs In Pune - 60287 Job Vacancies In Pune December 2026 - Naukri.com', NULL, 'intent_click', 1526471479, 'a57f58e6-b661-4057-ad55-fab866a29ff0', '2026-12-29 12:43:34.236+00', '2026-12-29 12:43:34.253338+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('b6207200-2dcf-44a9-9805-df32f63fe849', 'b6142034-4ec6-454b-b69a-65823da0652e', 'https://www.naukri.com/jobs-in-pune?ctcFilter=15to25&experience=3', 'Jobs In Pune - 1709 Job Vacancies In Pune December 2026 - Naukri.com', NULL, 'intent_click', 1526471479, 'cec52eb2-5081-4ee2-8cbf-5ca367e2c49c', '2026-12-29 12:43:48.448+00', '2026-12-29 12:43:48.470309+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('6a8e8ae7-54eb-499f-b9ab-1ff9d62d38e4', '82de9b96-ed0b-4e52-a354-fa72bee82a73', 'https://www.naukri.com/job-listings-gen-ai-engineer-fractal-analytics-ltd-pune-1-to-5-years-170926500635?src=cluster&sid=17985481803803882_6&xp=3&px=1', 'Gen AI Engineer - Pune - Fractal Analytics - 1 to 5 years of experience', NULL, 'intent_click', 1526471495, '03bfe1f7-0162-4545-a732-b4eb49e59192', '2026-12-29 12:44:24.01+00', '2026-12-29 12:44:24.03699+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('17adfd6c-e25e-4e79-a58c-50e61da2b1d9', '532886da-1991-4946-ba3f-19d5ddcf9e35', 'https://www.naukri.com/job-listings-gen-ai-engineer-fractal-analytics-ltd-pune-1-to-5-years-170926500635?showLB=1', 'Gen AI Engineer - Pune - Fractal Analytics - 1 to 5 years of experience', NULL, 'intent_click', 1526471495, '24e7275e-88f7-451f-b52c-fba6e81d7b1e', '2026-12-29 12:44:52.271+00', '2026-12-29 12:44:52.287836+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('a650b81c-771b-44be-9ec3-5de5894ffd14', '3aea2eab-f99d-432a-9f89-da17b78d99df', 'https://www.naukri.com/jobs-in-pune?ctcFilter=15to25&experience=1&functionAreaIdGid=5', 'Jobs In Pune - 87 Job Vacancies In Pune December 2026 - Naukri.com', NULL, 'intent_click', 1526471479, 'dd45d4c6-ad62-4161-be77-f948ea5e34a1', '2026-12-29 12:45:10.961+00', '2026-12-29 12:45:10.980707+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('f19a30f6-6f0d-4ec7-8a12-60d21c9406a5', 'fa46a355-500c-4811-91b7-4e46b53db481', 'https://cummins.jobs/pune-ind/ai-engineer/EA3D4C6274024936B3263EA802E6B7E9/job/?vs=1606&utm_source=LinkedIn.com-DE&utm_medium=Social+Media&utm_campaign=LinkedIn.com', 'AI Engineer', NULL, 'intent_click', 1526471580, '66edbceb-d3b2-4e01-8c52-03997c97d0b2', '2026-12-29 17:36:01.34+00', '2026-12-29 17:36:03.647312+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('64574306-28fa-4880-9f3c-b597e954681d', '24f3b37d-1560-43a5-a6a7-8a962c86a4ec', 'https://e2msolutions.keka.com/careers/jobdetails/70173?source=linkedin', 'Untitled page', NULL, 'intent_click', 1526471616, 'b50655ca-dabc-4835-918a-8b940365856f', '2026-12-29 18:21:33.293+00', '2026-12-29 18:21:34.058586+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('6244ade4-0b60-4099-99d5-85b0863c3bc4', '1363536f-7cec-4f45-898a-6296d44e51ac', 'https://e2msolutions.keka.com/careers/jobdetails/70173?source=linkedin', 'Untitled page', NULL, 'intent_click', 1526471620, 'c8546f6a-2225-48d0-81c7-e8e73bb4e93d', '2026-12-29 18:23:33.338+00', '2026-12-29 18:23:33.475095+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('1caffe85-cd89-43f4-8dfc-a1de7874cf14', 'ce1d4f50-cd75-451e-96c6-bc073c7a290f', 'https://www.naukri.com/job-listings-angular-developer-clover-infotech-pvt-ltd-mumbai-hyderabad-new-delhi-pune-chennai-gurugram-bengaluru-0-to-5-years-291226501525?src=seo_srp&sid=17985698412344219&xp=1&px=1', 'Angular Developer - Mumbai,Pune,Hyderabad,Chennai,New Delhi,Gurugram,Bengaluru - Clover Infotech - 0 to 5 years of experience', NULL, 'intent_click', 1526471660, '71a3426f-92ad-4c6e-b959-52f67cab41cc', '2026-12-29 18:44:17.53+00', '2026-12-29 18:44:18.129211+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('360ba07d-c324-4781-8ebc-d344f72e39ee', 'f714293d-27f0-4480-8b73-0c4525ed80d7', 'https://www.naukri.com/job-listings-trainee-engineer-i-bharat-electronics-limited-kolkata-mumbai-new-delhi-hyderabad-pune-chennai-bengaluru-0-to-5-years-291226500547?src=seo_srp&sid=17985698412344219&xp=4&px=1', 'Trainee Engineer-I - New Delhi,Mumbai,Chennai,Kolkata,Bengaluru,Hyderabad,Pune - Bharat Electronics (BEL) - 0 to 5 years of experience', NULL, 'intent_click', 1526471668, '11b66c51-7434-43c8-b7f0-3ee809498056', '2026-12-29 18:44:42.554+00', '2026-12-29 18:44:44.143823+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('55e2644c-2f4f-4256-8404-881e25704c1a', '52d5a0b4-31dd-4420-8dd7-213ed3f900f5', 'https://www.naukri.com/job-listings-ai-ml-engineer-vidushi-infotech-pune-0-to-1-years-281226012553?src=seo_srp&sid=17985698412344219&xp=7&px=1', 'Ai Ml Engineer - Pune - Vidushi Infotech - 0 to 1 years of experience', NULL, 'intent_click', 1526471676, '2709dc7a-2a3d-446b-9fd8-4dc8112fdede', '2026-12-29 18:45:08.919+00', '2026-12-29 18:45:09.057236+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('25151ada-d7e8-466c-8b1f-b833ee3b9a42', 'bf948dac-a9aa-4a4a-b876-443820af3fa8', 'https://apna.co/job/mumbai-bombay/project-manager-waterproofing-161186472', 'Project Manager - Waterproofing in Suncorp Solutions, Andheri East, Mumbai/Bombay | apna.co', NULL, 'intent_click', 1526471687, '8420c6dd-b84b-491e-9a41-3a2e98d6cf6b', '2026-12-29 18:46:50.691+00', '2026-12-29 18:46:51.088235+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('ef5f2550-3338-456e-93ec-3ba3906fb9cd', '071440f6-7f4d-4f04-9231-f7a51c27d1ec', 'https://apna.co/job/mumbai-bombay/project-manager-waterproofing-161186472', 'Project Manager - Waterproofing in Suncorp Solutions, Andheri East, Mumbai/Bombay | apna.co', NULL, 'intent_click', 1526471687, 'ccb608ed-1e15-41e6-a41c-afb6967371dd', '2026-12-29 18:46:58.697+00', '2026-12-29 18:46:58.98349+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('a8106e3d-d871-45a0-a236-102e3047c8b4', 'cbe2407f-da13-4117-96db-d60063c43862', 'https://apna.co/job/bengaluru-bangalore/sales-head-899896449', 'Sales Head in Trendcon Infra LLP, Halasahalli, Bengaluru/Bangalore | apna.co', NULL, 'intent_click', 1526471692, '35f0ac9c-0cc7-4cbb-be94-39e3bfaff1e7', '2026-12-29 18:47:18.536+00', '2026-12-29 18:47:18.626251+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('3fb0f463-9b0c-45b0-924c-d97506663262', 'fb9e119d-8aed-49c5-a50c-4f8f88ea168e', 'https://apna.co/job/hyderabad/radiologist-doctor-768741403', 'Radiologist Doctor in Rikvin Biotech Private Limited, Kondapur, Hyderabad | apna.co', NULL, 'intent_click', 1526471696, 'e6d12234-e2be-4ed7-8195-86927413ea0e', '2026-12-29 18:47:31.621+00', '2026-12-29 18:47:31.796328+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('62b73ac8-756b-4b7b-accb-773735e753a0', '65b4fcd2-56cd-4b8f-8acf-01ff24d2b99f', 'https://www.workindia.in/jobs/lead_generation_executive-undri-pune-10599362/', 'Ddm Media Solution company has vacancy of Lead Generation Executive in Undri, pune', NULL, 'intent_click', 1526471656, '0874b765-9016-4cd4-849e-29c8aaf03116', '2026-12-29 18:48:07.792+00', '2026-12-29 18:48:08.483461+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('6ed16dae-3514-417e-9bc2-80501a7775e4', '7ec09a7b-a796-4dbe-9608-4bbc79a9e779', 'https://www.workindia.in/jobs/hr_intern-bavdhan-pune-12344542/', 'CAREER SOLUTIONS company has vacancy of Hr Intern in Bavdhan, pune', NULL, 'intent_click', 1526471656, '20a58ad6-409b-44e7-8b92-073b5bfc482b', '2026-12-29 18:48:46.391+00', '2026-12-29 18:48:46.481522+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('c503c7e4-ea9b-49bc-84c7-d1c8e7949980', 'a9d11ca6-9cd0-49c0-b4b7-ff777e805455', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=28a93c72f149a490', '300 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471656, '939d7579-9db3-4d2c-a577-17546a9f8d66', '2026-12-29 18:53:29.73+00', '2026-12-29 18:53:30.982076+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('e1545ff7-281f-4d0d-9f51-fe6b164b8aae', 'f3d4af0a-4d03-4280-94f8-61787d444271', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=d79c79956e9c4d3a', '300 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471656, 'e19d52c9-ae56-40f5-aa08-1130d540884b', '2026-12-29 18:53:40.701+00', '2026-12-29 18:53:40.741864+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('b63b2391-4aa6-4f5e-b5db-3190081f2848', 'ff173aea-ed89-4c67-b1c7-3e62f5723c1e', 'https://in.indeed.com/jobs?q=&l=pune%2C+maharashtra&radius=25&sc=0kf%3Aattr%28DSQF7%29%3B&from=searchOnDesktopSerp&vjk=bd92c6ec3815632e', '300 Job Vacancies in Pune, Maharashtra | Indeed', NULL, 'intent_click', 1526471656, '7e496e44-575e-4052-a7c4-9327f1dcbd74', '2026-12-29 18:53:55.199+00', '2026-12-29 18:53:55.247271+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('55aeecc9-0886-4ef1-88c1-b4bf4ff00cb0', '4fe470ae-da78-4846-aa2f-7aa9255de15b', 'https://getlokalapp.com/jobs/jobs-in-pune', 'Jobs in pune | Find Job Vacancies in pune : https://getlokalapp.com/jobs', NULL, 'intent_click', 1526471656, '9180155c-1ddc-49fe-8ede-384d5770ab5d', '2026-12-29 19:00:08.882+00', '2026-12-29 19:00:11.076769+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('d08b55fe-0c38-4468-b5d5-a4536f3a8b68', '8b297fca-61c4-4f6d-abdc-7bdc48de1957', 'https://apna.co/job/pune/dispatch-executive-546995767', 'Dispatch Executive in Avilash Engineering Corporation, Council Hall (Police Commissioner Office), Pune | apna.co', NULL, 'intent_click', 1526471749, '7d662998-f515-4a85-8ba9-812da6ba43be', '2026-12-29 20:28:09.834+00', '2026-12-29 20:28:11.310534+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('db9ec855-43ef-48c3-a5b5-3487b6d7c8a8', 'b06c4306-4c99-4c42-bd00-0fd2ab0b7212', 'https://apna.co/job/1841222617', 'Associate Manager - Inventory Operations in Pattern | apna.co', NULL, 'intent_click', 1526471753, '9048dd7a-d854-42b0-95ab-a8a2cb6449fd', '2026-12-29 20:28:39.794+00', '2026-12-29 20:28:40.089222+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('5fd48cf7-605e-44e2-a50f-0538cdbf6edf', '3cb2f33d-db9a-4ffd-8814-92aec842d22c', 'https://www.randstad.in/jobs/admin-facility-officer_pune_4d9adf43-33a4-417d-8aa4-aca9655549bf/', 'Admin & facility Officer Job in Pune, Maharashtra | Randstad', NULL, 'intent_click', 1526471736, 'a8cef146-46de-49a1-b0c3-5b11f77367dd', '2026-12-29 20:29:18.705+00', '2026-12-29 20:29:20.490427+00', '{}');
INSERT INTO public.raw_events (id, client_event_id, url, page_title, referrer, trigger_type, tab_id, nav_chain_id, captured_at, received_at, payload) VALUES ('c452334a-ebeb-4ffd-bd5c-7ebec50e8dec', '7bf8d6fd-7dba-4712-8969-3ac81971b083', 'https://getlokalapp.com/jobs/details?jobId=1050346', 'Creative-and-Media-in-Pune-with-1to3Years Job Id : 1050346 : Lokal App Jobs', NULL, 'intent_click', 1526471758, 'c071c75c-cc1f-46c5-9cce-df5e654bb899', '2026-12-29 20:30:04.342+00', '2026-12-29 20:30:04.644386+00', '{}');


--
-- Data for Name: url_patterns; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('1d600452-fec7-4173-bade-410b4e1990e4', 'greenhouse', 'confirmation', 'greenhouse\.io/(?P<company>[^/?#]+)/jobs/(?P<external_id>\d+)/confirmation', NULL, 5, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('e84ba917-c71e-4ac8-b9fd-6a13b85ee6a5', 'lever', 'confirmation', 'jobs\.lever\.co/(?P<company>[^/?#]+)/(?P<external_id>[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/thanks', NULL, 5, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('d961dc8c-9c2a-45eb-bf24-9d837a477cc2', 'greenhouse', 'ats', 'greenhouse\.io/(?P<company>[^/?#]+)/jobs/(?P<external_id>\d+)', '^Job Application for (?P<role>.+?) at (?P<company>.+)$', 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('9682f5dd-36b9-4fc5-b1da-2f17b1fd998c', 'greenhouse', 'ats', '[?&]gh_jid=(?P<external_id>\d+)', NULL, 11, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('fb27a30c-4721-432a-8514-ca4d3b671ee5', 'lever', 'ats', 'jobs\.lever\.co/(?P<company>[^/?#]+)/(?P<external_id>[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})', '^(?P<company>.+?) - (?P<role>.+)$', 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('1578a0e9-1833-4941-ae05-87c7c6c635ce', 'workday', 'ats', '(?P<company>[a-z0-9-]+)\.wd\d+\.myworkdayjobs\.com/(?:[^?#]*/)?job/(?:[^/?#]+/)*[^/?#]*_(?P<external_id>[A-Za-z0-9-]+)', NULL, 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('267fc65a-b748-4a96-b1ef-24e07030a444', 'ashby', 'ats', 'jobs\.ashbyhq\.com/(?P<company>[^/?#]+)/(?P<external_id>[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})', '^(?P<role>.+?) @ (?P<company>.+)$', 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('1f562486-5d29-4219-9c33-85f6c9ed71c8', 'smartrecruiters', 'ats', 'jobs\.smartrecruiters\.com/(?P<company>[^/?#]+)/(?P<external_id>\d+)(?:-(?P<role>[^/?#]+))?', NULL, 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('e83fa5d2-719f-42dc-9d9c-8c95c8ba53cc', 'icims', 'ats', 'careers-(?P<company>[a-z0-9-]+)\.icims\.com/jobs/(?P<external_id>\d+)(?:/(?P<role>[^/?#]+))?', NULL, 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('3720867c-6046-461d-886c-68cfbfd47a4c', 'eightfold', 'ats', '(?P<company>[a-z0-9-]+)\.eightfold\.ai/careers(?:/job/|\?(?:[^#]*&)?pid=)(?P<external_id>\d{6,})', 'Careers at (?P<company>[^|]+?)\s*(?:\||$)', 10, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('214fdc38-c700-41e6-9efb-974bd6a70aaa', 'eightfold', 'ats', '/careers(?:/job/|\?(?:[^#]*&)?pid=)(?P<external_id>\d{6,})', 'Careers at (?P<company>[^|]+?)\s*(?:\||$)', 60, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('59e54738-1ab6-4f6a-bbaa-72cf1ef11014', 'linkedin', 'aggregator', 'linkedin\.com/jobs/view/(?:[^/?#]*-)?(?P<external_id>\d{6,})', '^(?:\(\d+\)\s*)?(?P<company>.+?) hiring (?P<role>.+?) in ', 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('e0536408-0b92-4669-9f41-68a41acfd89f', 'linkedin', 'aggregator', 'linkedin\.com/jobs/[^?#]*\?(?:[^#]*&)?currentJobId=(?P<external_id>\d{6,})', NULL, 51, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('ca92a371-e29b-4327-95e3-5f4a78922c23', 'shine', 'job_board', 'shine\.com/jobs/(?P<role>[^/?#]+)/(?P<company>[^/?#]+)/(?P<external_id>\d+)', NULL, 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('421c82a7-bea3-4deb-b7ef-2160aa12771a', 'naukri', 'job_board', 'naukri\.com/job-listings-[^?#]*?-(?P<external_id>\d{9,})', '^(?P<role>.+?) - (?P<company>.+?) - ', 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('dfd8f041-b2e0-439b-8b2d-307bf32189c2', 'indeed', 'aggregator', 'indeed\.[a-z.]+/(?:m/)?(?:viewjob|rc/clk|pagead/clk)[^#]*[?&]jk=(?P<external_id>[0-9a-f]+)', '^(?P<role>.+?) - (?P<company>.+?) - .*Indeed', 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('1d2a89da-96f4-4bb0-bb89-3c3a35dba4a6', 'glassdoor', 'aggregator', 'glassdoor\.[a-z.]+/job-listing/[^#]*[?&]jl=(?P<external_id>\d+)', NULL, 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('aac9e5b1-705d-4257-8b43-5fef7ec27bb3', 'wellfound', 'aggregator', 'wellfound\.com/jobs/(?P<external_id>\d+)(?:-(?P<role>[^/?#]+))?', NULL, 50, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('bc41154a-3735-4cba-978e-6a7fb0108157', 'generic', 'confirmation', '/(?:thank-?you|thanks|application-?(?:submitted|received|complete))(?:[/?#]|$)', NULL, 200, true, '2026-12-25 15:14:56.598482+00');
INSERT INTO public.url_patterns (id, ats, kind, url_regex, title_regex, priority, enabled, created_at) VALUES ('f9f6e538-043a-49d7-9a14-1fba84429234', 'generic', 'confirmation', '[?&](?:submitted|applied|application_submitted)=(?:true|1)\b', NULL, 200, true, '2026-12-25 15:14:56.598482+00');


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: application_events application_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_events
    ADD CONSTRAINT application_events_pkey PRIMARY KEY (id);


--
-- Name: applications applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT applications_pkey PRIMARY KEY (id);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: manual_overrides manual_overrides_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.manual_overrides
    ADD CONSTRAINT manual_overrides_pkey PRIMARY KEY (id);


--
-- Name: raw_event_dispositions raw_event_dispositions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.raw_event_dispositions
    ADD CONSTRAINT raw_event_dispositions_pkey PRIMARY KEY (raw_event_id);


--
-- Name: raw_events raw_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.raw_events
    ADD CONSTRAINT raw_events_pkey PRIMARY KEY (id);


--
-- Name: applications uq_applications_dedup_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT uq_applications_dedup_key UNIQUE (dedup_key);


--
-- Name: companies uq_companies_normalized_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT uq_companies_normalized_key UNIQUE (normalized_key);


--
-- Name: manual_overrides uq_manual_overrides_dedup_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.manual_overrides
    ADD CONSTRAINT uq_manual_overrides_dedup_key UNIQUE (dedup_key);


--
-- Name: raw_events uq_raw_events_client_event_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.raw_events
    ADD CONSTRAINT uq_raw_events_client_event_id UNIQUE (client_event_id);


--
-- Name: url_patterns url_patterns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.url_patterns
    ADD CONSTRAINT url_patterns_pkey PRIMARY KEY (id);


--
-- Name: ix_raw_event_dispositions_outcome; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_raw_event_dispositions_outcome ON public.raw_event_dispositions USING btree (outcome);


--
-- Name: application_events fk_application_events_application_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_events
    ADD CONSTRAINT fk_application_events_application_id FOREIGN KEY (application_id) REFERENCES public.applications(id);


--
-- Name: application_events fk_application_events_raw_event_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_events
    ADD CONSTRAINT fk_application_events_raw_event_id FOREIGN KEY (raw_event_id) REFERENCES public.raw_events(id);


--
-- Name: applications fk_applications_company_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.applications
    ADD CONSTRAINT fk_applications_company_id FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: raw_event_dispositions raw_event_dispositions_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.raw_event_dispositions
    ADD CONSTRAINT raw_event_dispositions_application_id_fkey FOREIGN KEY (application_id) REFERENCES public.applications(id) ON DELETE SET NULL;


--
-- Name: raw_event_dispositions raw_event_dispositions_raw_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.raw_event_dispositions
    ADD CONSTRAINT raw_event_dispositions_raw_event_id_fkey FOREIGN KEY (raw_event_id) REFERENCES public.raw_events(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict c3rZvaGBnHilosMNhCcqqGWcelZcZ6RqrZP2U7xZQYo0SYjJrdpcG66FjR24rjN

