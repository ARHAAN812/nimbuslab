-- Run in Supabase SQL editor before setting SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY.
create table if not exists hosts(id text primary key,data jsonb not null);
create table if not exists vms(id text primary key,data jsonb not null);
create table if not exists events(id text primary key,data jsonb not null);
create table if not exists settings(id text primary key,data jsonb not null);
insert into hosts(id,data) values
('host-1','{"id":"host-1","name":"Nimbus 01","poweredOn":true}'),
('host-2','{"id":"host-2","name":"Nimbus 02","poweredOn":true}'),
('host-3','{"id":"host-3","name":"Nimbus 03","poweredOn":true}'),
('host-4','{"id":"host-4","name":"Nimbus 04","poweredOn":true}') on conflict do nothing;
insert into settings(id,data) values('main','{"placement":"best-fit"}') on conflict do nothing;
