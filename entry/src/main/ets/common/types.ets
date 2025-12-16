export interface OperationResult {
  success: boolean;
  message: string;
  id?: number;
}

export interface LoginParams {
  username: string;
  password: string;
}