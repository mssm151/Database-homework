export interface ActivityModel {
  id: number;
  partyId: number;
  startTime: string;
  endTime: string;
  place: string;
  applied: number;
  total: number;
  isRecruiting: boolean;
  isEnded: boolean;
  description: string;
  name?: string;
  imageUrl?: string;
  tag?: string;
  organizerId?: number;
  categoryId?: number;
}