const cds = require('@sap/cds');

/**
 * ACTIVITY — Helpdesk custom logic
 * Fill in each TODO. The `after CREATE` handler at the bottom is done
 * for you as a worked example of the pattern to follow.
 */
class HelpdeskService extends cds.ApplicationService {
  init() {
    const { Tickets, Comments, Agents } = this.entities;

    // ---- Validation: new tickets need a category and a subject ----
    this.before('CREATE', 'Tickets', (req) => {
      // TODO: reject the request with req.error(400, message, target) if
      // req.data.category_ID is missing, and again if req.data.subject
      // is missing.
      if (!req.data.category_ID)
        req.error(400, 'A category is required to create a ticket.', 'category_ID');
      if (!req.data.subject)
        req.error(400, 'A subject is required to create a ticket.', 'subject');
    });

    // ---- Structured error: block updates that try to "re-close" a closed ticket ----
    this.before('UPDATE', 'Tickets', async (req) => {
      // TODO: only if req.data.status === 'CLOSED' —
      //   1. look up the ticket's *current* status with
      //      SELECT.one.from(Tickets, req.data.ID).columns('status')
      //   2. if it's already 'CLOSED', reject the request using a
      //      structured error object: req.error({ code, message, target })
      //      instead of the plain req.error(400, message, target) form.
      if (req.data.status === 'CLOSED') {
        const ticket = await SELECT.one.from(Tickets, req.data.ID).columns('status');
        if (ticket?.status === 'CLOSED')
          req.error({ code: 'ALREADY_CLOSED', message: 'Ticket is already closed.', target: 'status' });
      }
    });

    // ---- Custom action: closeTicket ----
    // Requires a resolution note, sets status to CLOSED, and logs the resolution as a Comment.
    this.on('closeTicket', 'Tickets', async (req) => {
      const { ID } = req.params[0];
      const { resolution } = req.data;

      // TODO 1: reject with 400 if `resolution` is missing.
      // TODO 2: look up the ticket (SELECT.one.from(Tickets, ID).columns('status'));
      //         reject with 404 if it doesn't exist.
      // TODO 3: reject with a structured error (code: 'ALREADY_CLOSED') if the
      //         ticket's status is already 'CLOSED'.
      // TODO 4: UPDATE(Tickets, ID) to set status to 'CLOSED'.
      // TODO 5: INSERT.into(Comments) a new comment on this ticket recording
      //         the resolution text (e.g. `Ticket closed: ${resolution}`).
      // TODO 6: return the updated ticket — SELECT.one.from(Tickets, ID).
      if (!resolution)
        return req.error(400, 'A resolution note is required to close a ticket.', 'resolution');

      const ticket = await SELECT.one.from(Tickets, ID).columns('status');
      if (!ticket)
        return req.error(404, `Ticket ${ID} not found.`);

      if (ticket.status === 'CLOSED')
        return req.error({ code: 'ALREADY_CLOSED', message: 'Ticket is already closed.', target: 'status' });

      await UPDATE(Tickets, ID).with({ status: 'CLOSED' });

      await INSERT.into(Comments).entries({
        ticket_ID: ID,
        text: `Ticket closed: ${resolution}`,
      });

      return SELECT.one.from(Tickets, ID);
    });

    // ---- Custom action: reassignTicket ----
    // Moves a ticket to a different agent; validates the agent actually exists.
    this.on('reassignTicket', 'Tickets', async (req) => {
      const { ID } = req.params[0];
      const { agentID } = req.data;

      // TODO 1: reject with 400 if `agentID` is missing.
      // TODO 2: look up the agent (SELECT.one.from(Agents, agentID)); reject
      //         with 404 if it doesn't exist.
      // TODO 3: UPDATE(Tickets, ID) to set assignee_ID to the new agentID.
      // TODO 4: return the updated ticket — SELECT.one.from(Tickets, ID).
      if (!agentID)
        return req.error(400, 'An agentID is required to reassign a ticket.', 'agentID');

      const agent = await SELECT.one.from(Agents, agentID);
      if (!agent)
        return req.error(404, `Agent ${agentID} not found.`);

      await UPDATE(Tickets, ID).with({ assignee_ID: agentID });

      return SELECT.one.from(Tickets, ID);
    });

    // ---- Custom function: getTicketCount ----
    // Read-only: counts tickets, optionally filtered by status.
    this.on('getTicketCount', async (req) => {
      // TODO: read req.data.status (it may be undefined). SELECT tickets from
      // Tickets, filtering by status only if one was passed, and return the
      // *count* of matching rows (not the rows themselves).
      const { status } = req.data;
      const query = SELECT.from(Tickets).columns('count(*) as count');
      if (status) query.where({ status });
      const result = await query;
      return result[0].count;
    });

    // ---- after CREATE: log new tickets (stand-in for a real notification) ----
    // (worked example — no change needed)
    this.after('CREATE', 'Tickets', (ticket) => {
      console.log(`[HelpdeskService] Ticket created: ${ticket.ticketNumber ?? ticket.ID}`);
    });

    return super.init();
  }
}

module.exports = HelpdeskService;
