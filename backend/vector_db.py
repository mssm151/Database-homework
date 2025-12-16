import numpy as np
from typing import List, Dict
# 确保导入千问向量生成函数（根据实际路径调整）
# from app import qwen_vector

class SimpleVectorDB:
    def __init__(self):
        # 存储格式: {entity_id: vector}
        self.vectors: Dict[int, List[float]] = {}

    def insert_vector(self, vector: List[float], entity_id: int) -> int:
        """插入向量，返回实体ID（直接用entity_id作为标识）"""
        # 验证向量维度与千问模型输出一致（假设千问输出为128维）
        if len(vector) != 128:
            raise ValueError("向量维度必须为128（千问模型标准输出）")
        self.vectors[entity_id] = vector
        return entity_id

    def search_similar(self, query_vector: List[float], top_k: int = 5) -> List[Dict]:
        """搜索与查询向量最相似的前k个实体（余弦相似度）"""
        if not self.vectors:
            return []

            # 转换为numpy数组便于计算
        query_np = np.array(query_vector, dtype=np.float32)
        similarities = []

        for entity_id, vec in self.vectors.items():
            vec_np = np.array(vec, dtype=np.float32)
            # 计算余弦相似度
            dot_product = np.dot(query_np, vec_np)
            norm_query = np.linalg.norm(query_np)
            norm_vec = np.linalg.norm(vec_np)
            if norm_query == 0 or norm_vec == 0:
                similarity = 0.0
            else:
                similarity = dot_product / (norm_query * norm_vec)
            similarities.append({
                "entity_id": entity_id,
                "similarity": float(similarity)  # 转为Python原生float
            })

        # 按相似度降序排序，取前top_k
        similarities.sort(key=lambda x: x["similarity"], reverse=True)
        return similarities[:top_k]

    def add_vector_from_text(self, entity_id: int, text: str) -> None:
        """通过千问模型从文本生成并添加向量"""
        from app import qwen_vector

        # 调用千问模型生成向量
        vector = qwen_vector(text)
        # 验证千问模型输出维度
        if len(vector) != 128:
            raise ValueError(f"千问模型输出维度错误，期望128，实际{len(vector)}")
        # 调用现有插入方法存储向量
        self.insert_vector(vector, entity_id)

    def delete_vector(self, entity_id: int) -> None:
        """删除指定实体ID的向量"""
        if entity_id in self.vectors:
            del self.vectors[entity_id]

    def get_vector(self, entity_id: int) -> List[float]:
        """获取指定实体ID的向量（新增辅助方法）"""
        return self.vectors.get(entity_id)

    def add_vector(self, entity_id: int, text: str):
        """添加实体向量，使用千问模型生成向量"""

        from app import qwen_vector  # 导入千问向量生成函数
        vector = qwen_vector(text)
        # 确保向量维度正确
        if len(vector) != 128:
            raise ValueError("向量维度必须为128")
        # 存储向量逻辑
        self._db.insert({
            "entity_id": entity_id,
            "vector": vector
        })
        self._db.flush()

    def delete_vector(self, entity_id: int) -> None:
        """删除指定实体ID的向量"""
        if entity_id in self.vectors:
            del self.vectors[entity_id]

