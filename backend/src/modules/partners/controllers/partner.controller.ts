import { Response } from 'express';
import { created, ok, paginated } from '../../../common/http/response.js';
import { pageQuery, parse } from '../../../common/validation/schemas.js';
import { AuthRequest } from '../../../middlewares/auth.middleware.js';
import { getInput, ValidatedInput } from '../../../middlewares/validate.middleware.js';
import type {
  AdminApplicationQuery, ApplicationRejectBody, PartnerApplicationBody, PartnerIdParams, PartnerPolicyBody,
} from '../partner.validator.js';
import type {
  AdminPosterQuery, PosterApproveBody, PosterAvailabilityQuery, PosterCreateBody, PosterRejectBody, PosterUpdateBody,
} from '../poster.validator.js';
import * as directoryService from '../services/directory.service.js';
import * as partnerService from '../services/partner.service.js';
import * as posterService from '../services/poster.service.js';

const idOf = (res: Response) => getInput<ValidatedInput<undefined, PartnerIdParams>>(res).params.id;
const page = (req: AuthRequest) => parse(pageQuery({ defaultLimit: 20, maxLimit: 50 }), req.query);

/* ---------- Đối Tác RoundStore ---------- */

export async function overview(req: AuthRequest, res: Response) {
  ok(res, await directoryService.overview(req.user?.userId));
}

export async function runningPosters(_req: AuthRequest, res: Response) {
  ok(res, await posterService.listRunningPosters());
}

export async function followed(req: AuthRequest, res: Response) {
  const { items, page: info } = await directoryService.listFollowedPartners(req.user!.userId, page(req));
  paginated(res, items, info);
}

export async function followedListings(req: AuthRequest, res: Response) {
  const { items, page: info } = await directoryService.listFollowedListings(req.user!.userId, page(req));
  paginated(res, items, info);
}

export async function suggestions(req: AuthRequest, res: Response) {
  const { limit } = parse(pageQuery({ defaultLimit: 10, maxLimit: 20 }), req.query);
  ok(res, await directoryService.listSuggestedPartners(req.user!.userId, limit));
}

/* ---------- hồ sơ của tôi ---------- */

export async function mine(req: AuthRequest, res: Response) {
  ok(res, await partnerService.getMyPartner(req.user!.userId));
}

export async function apply(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, PartnerApplicationBody>>(res);
  ok(res, await partnerService.submitApplication(req.user!.userId, body));
}

export async function updatePolicy(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, PartnerPolicyBody>>(res);
  ok(res, await partnerService.updatePolicy(req.user!.userId, body));
}

/* ---------- poster của tôi ---------- */

export async function myPosters(req: AuthRequest, res: Response) {
  ok(res, await posterService.getMyPosters(req.user!.userId));
}

export async function posterAvailability(req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<PosterAvailabilityQuery>>(res);
  ok(res, await posterService.checkAvailability(req.user!.userId, query));
}

export async function createPoster(req: AuthRequest, res: Response) {
  const { body } = getInput<ValidatedInput<undefined, undefined, PosterCreateBody>>(res);
  created(res, await posterService.createPoster(req.user!.userId, body));
}

export async function updatePoster(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, PartnerIdParams, PosterUpdateBody>>(res);
  ok(res, await posterService.updatePoster(req.user!.userId, params.id, body));
}

export async function stopPoster(req: AuthRequest, res: Response) {
  ok(res, await posterService.stopPoster(req.user!.userId, idOf(res)));
}

/* ---------- admin ---------- */

export async function adminApplications(_req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<AdminApplicationQuery>>(res);
  ok(res, await partnerService.adminListApplications(query.status));
}

export async function approveApplication(req: AuthRequest, res: Response) {
  ok(res, await partnerService.approveApplication(req.user!.userId, idOf(res)));
}

export async function rejectApplication(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, PartnerIdParams, ApplicationRejectBody>>(res);
  ok(res, await partnerService.rejectApplication(req.user!.userId, params.id, body.note));
}

export async function revokePartner(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, PartnerIdParams, ApplicationRejectBody>>(res);
  ok(res, await partnerService.revokePartner(req.user!.userId, params.id, body.note));
}

export async function adminPosters(_req: AuthRequest, res: Response) {
  const { query } = getInput<ValidatedInput<AdminPosterQuery>>(res);
  ok(res, await posterService.adminListPosters(query));
}

export async function approvePoster(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, PartnerIdParams, PosterApproveBody>>(res);
  ok(res, await posterService.approvePoster(req.user!.userId, params.id, body));
}

export async function rejectPoster(req: AuthRequest, res: Response) {
  const { params, body } = getInput<ValidatedInput<undefined, PartnerIdParams, PosterRejectBody>>(res);
  ok(res, await posterService.rejectPoster(req.user!.userId, params.id, body));
}

export async function removePoster(req: AuthRequest, res: Response) {
  ok(res, await posterService.removeApprovedPoster(req.user!.userId, idOf(res)));
}
