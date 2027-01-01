-- À exécuter UNE fois dans Supabase > SQL Editor
alter table membres add column if not exists cree_le timestamptz not null default now();

create or replace function inscrire(p_nom text) returns text
language plpgsql security definer set search_path = public as $$
declare v_nom text := regexp_replace(trim(p_nom), '\s+', ' ', 'g'); v_id text;
begin
  if v_nom is null or length(v_nom) < 3 or length(v_nom) > 60 then
    raise exception 'nom_invalide';
  end if;
  -- protection contre les abus : 100 inscriptions par heure au maximum
  if (select count(*) from membres where cree_le > now() - interval '1 hour') >= 100 then
    raise exception 'trop_inscriptions';
  end if;
  loop
    begin
      insert into membres (nom) values (v_nom) returning id into v_id;
      return v_id;
    exception when unique_violation then  -- numéro déjà pris : on essaie le suivant
    end;
  end loop;
end $$;

revoke execute on function inscrire(text) from public;
grant execute on function inscrire(text) to anon, authenticated;
