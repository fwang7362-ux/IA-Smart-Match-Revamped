/**
 * The signed-in Event Host's own Speaker Requests.
 *
 * The read is self-scoped by the verified principal on the server. The browser
 * supplies only the unit granted by `GET /v1/me/portals`; it never supplies a
 * host, user, tenant, or role identifier. This page must not use the
 * Connector's unit-wide request queue, which would be both unauthorized and a
 * disclosure of other hosts' request text.
 */

import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router";
import { CalendarDays, RefreshCw } from "lucide-react";

import {
  ApiRequestError,
  fetchMySpeakerRequests,
  type SpeakerRequest,
  type SpeakerRequestList,
} from "../../../lib/api";
import { PortalIdentityCard } from "../../components/PortalContent";
import { grantedPortal } from "../../components/PortalGate";
import { usePortalAccess } from "../../hooks/usePortalAccess";
import { useAuthenticatedPrincipal } from "../../hooks/useSession";

function requestWhen(request: SpeakerRequest): string {
  if (request.time.precision === "exact" && request.time.starts_at !== null) {
    const zone = request.time.time_zone ?? "zone unstated";
    return `${new Date(request.time.starts_at).toLocaleString()} (${zone})`;
  }
  if (request.time.on_date !== null) {
    return `${request.time.on_date} — day only`;
  }
  return "No date on record";
}

function RequestCard({ request }: { request: SpeakerRequest }) {
  return (
    <li className="rounded-2xl border border-border bg-card p-5 shadow-sm">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2 className="font-semibold text-foreground">{request.title}</h2>
          <p className="mt-1 flex items-center gap-2 text-sm text-muted-foreground">
            <CalendarDays className="h-4 w-4" aria-hidden="true" />
            {requestWhen(request)}
          </p>
        </div>
        <span className="rounded-full border border-border px-2.5 py-1 text-xs text-muted-foreground">
          {request.publication_status} · review {request.review_status}
        </span>
      </div>

      {request.description === null ? null : (
        <p className="mt-4 text-sm leading-6 text-muted-foreground">{request.description}</p>
      )}

      <dl className="mt-4 grid gap-x-5 gap-y-2 text-sm sm:grid-cols-[8rem_1fr]">
        <dt className="text-muted-foreground">Reference</dt>
        <dd className="break-all font-mono text-xs text-foreground">{request.request_id}</dd>
        <dt className="text-muted-foreground">Industries</dt>
        <dd className="text-foreground">
          {request.industries.map((item) => item.display_name).join(", ")}
        </dd>
        <dt className="text-muted-foreground">Roles</dt>
        <dd className="text-foreground">
          {request.roles.map((item) => item.display_name).join(", ")}
        </dd>
        <dt className="text-muted-foreground">Last updated</dt>
        <dd className="text-foreground">{new Date(request.updated_at).toLocaleString()}</dd>
      </dl>
    </li>
  );
}

export function VolunteerMyRequests() {
  const principal = useAuthenticatedPrincipal();
  const portalAccess = usePortalAccess();
  const grant = grantedPortal(portalAccess, "volunteer");
  const unitId = grant?.default_unit_id ?? null;

  const [listing, setListing] = useState<SpeakerRequestList | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const load = useCallback(async () => {
    if (unitId === null) return;
    setLoading(true);
    setError(null);
    setListing(null);
    try {
      setListing(await fetchMySpeakerRequests(unitId));
    } catch (cause) {
      setListing(null);
      setError(
        cause instanceof ApiRequestError
          ? cause.message
          : "Your Speaker Requests could not be read and the server gave no reason.",
      );
    } finally {
      setLoading(false);
    }
  }, [unitId]);

  useEffect(() => {
    void load();
  }, [load]);

  if (grant === null) return null;

  return (
    <div className="space-y-6">
      <PortalIdentityCard me={principal} grant={grant} />

      <section className="rounded-2xl border border-border p-6">
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div>
            <h1 className="text-2xl font-semibold text-foreground">My Speaker Requests</h1>
            <p className="mt-2 max-w-3xl text-sm leading-6 text-muted-foreground">
              These are the requests filed by this signed-in account. Other Event Hosts&apos;
              requests are never included.
            </p>
          </div>
          <div className="flex gap-2">
            <button
              type="button"
              onClick={() => void load()}
              disabled={unitId === null || loading}
              className="inline-flex items-center gap-2 rounded-lg border border-border px-3 py-2 text-sm font-medium text-foreground disabled:opacity-50"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? "animate-spin" : ""}`} aria-hidden="true" />
              Refresh
            </button>
            <Link
              to="/volunteer-portal/speaker-request"
              className="rounded-lg bg-primary px-3 py-2 text-sm font-medium text-primary-foreground"
            >
              File a request
            </Link>
          </div>
        </div>

        {unitId === null ? (
          <p className="mt-5 rounded-lg border border-border bg-muted/30 p-4 text-sm text-muted-foreground">
            The server has not assigned this account a unit, so there is no request list to read.
          </p>
        ) : error !== null ? (
          <p role="alert" className="mt-5 rounded-lg border border-destructive/40 bg-destructive/5 p-4 text-sm">
            {error}
          </p>
        ) : listing === null ? (
          <p className="mt-5 text-sm text-muted-foreground">Loading…</p>
        ) : listing.requests.length === 0 ? (
          <div className="mt-5 rounded-xl border border-dashed border-border bg-muted/30 p-5">
            <p className="text-sm font-medium text-foreground">No recorded requests to show.</p>
            <p className="mt-2 text-sm leading-6 text-muted-foreground">
              Requests filed before 7 September 2026 are not listed because the server did not
              record who filed them. You can file a new request without guessing at older records.
            </p>
          </div>
        ) : (
          <>
            <ul className="mt-5 space-y-3">
              {listing.requests.map((request) => (
                <RequestCard key={request.request_id} request={request} />
              ))}
            </ul>
            {listing.truncated ? (
              <p className="mt-4 text-sm text-muted-foreground">
                The server capped this list; more of your requests exist than are shown here.
              </p>
            ) : null}
          </>
        )}
      </section>
    </div>
  );
}
