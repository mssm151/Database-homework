export interface UserModel {
  id?: number;
  username: string;
  password: string;
  nickname?: string;
  avatar?: string;
  role?: string; // 'admin' | 'user'
}
