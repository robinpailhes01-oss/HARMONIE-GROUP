-- EN ATTENTE DE L'OK DE ROBIN (migration en production). Ne pas appliquer sans lui.
-- But : que le comptable écrive dans la compta avec un accès limité aux tables compta_*,
-- au lieu de l'accès administrateur du connecteur Supabase.
-- Le mot de passe n'est jamais écrit ici : Robin le définit dans Supabase.
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'comptable_ecriture') then
    create role comptable_ecriture login nosuperuser nocreatedb nocreaterole noinherit nobypassrls;
  end if;
end $$;
grant usage on schema public to comptable_ecriture;
grant select on public.compta_comptes to comptable_ecriture;
grant update (solde, solde_au) on public.compta_comptes to comptable_ecriture;
grant select, insert on public.compta_mouvements to comptable_ecriture;
grant update (classement, statut, nature, ticket_joint, libelle) on public.compta_mouvements to comptable_ecriture;
grant select, insert, update on public.compta_regles_marchands to comptable_ecriture;
create policy ecriture_comptable on public.compta_comptes for all to comptable_ecriture using (true) with check (true);
create policy ecriture_comptable on public.compta_mouvements for all to comptable_ecriture using (true) with check (true);
create policy ecriture_comptable on public.compta_regles_marchands for all to comptable_ecriture using (true) with check (true);
alter role comptable_ecriture set statement_timeout = '20s';
alter role comptable_ecriture connection limit 3;
-- Aucun droit delete : on ne supprime jamais une ligne de compta.
