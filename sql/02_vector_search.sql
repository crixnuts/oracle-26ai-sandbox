-- 02_vector_search.sql
-- AI Vector Search basics: store vectors, run similarity search.
-- Run as a non-SYSTEM user (see the end of 01_connect_check.sql).
-- Tiny 3-dimension vectors keep this readable; real embeddings have 384-1536+ dims.

DROP TABLE IF EXISTS docs PURGE;

CREATE TABLE docs (
  id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title     VARCHAR2(100),
  embedding VECTOR(3, FLOAT32)
);

-- Pretend axes are (cats, dogs, cars).
INSERT INTO docs (title, embedding) VALUES ('Kitten care',      '[0.9, 0.1, 0.0]');
INSERT INTO docs (title, embedding) VALUES ('Puppy training',   '[0.1, 0.9, 0.0]');
INSERT INTO docs (title, embedding) VALUES ('Engine repair',    '[0.0, 0.1, 0.9]');
INSERT INTO docs (title, embedding) VALUES ('Pets and vet bills','[0.6, 0.6, 0.1]');
COMMIT;

-- Nearest neighbours to a "cat-ish" query vector (smaller distance = closer).
SELECT title,
       VECTOR_DISTANCE(embedding, TO_VECTOR('[1.0, 0.0, 0.0]'), COSINE) AS dist
FROM   docs
ORDER  BY dist
FETCH  FIRST 3 ROWS ONLY;

-- Same idea using the approximate-search syntax (uses an index when present).
SELECT title
FROM   docs
ORDER  BY VECTOR_DISTANCE(embedding, TO_VECTOR('[0.0, 0.0, 1.0]'), EUCLIDEAN)
FETCH  APPROXIMATE FIRST 2 ROWS ONLY;

-- IVF index lives on disk. (HNSW needs the vector memory pool configured
-- by an admin and is not worth the RAM on a 2 GB Free instance.)
CREATE VECTOR INDEX docs_ivf_idx ON docs (embedding)
  ORGANIZATION NEIGHBOR PARTITIONS
  DISTANCE COSINE
  WITH TARGET ACCURACY 90;

-- Next steps: load an ONNX embedding model with DBMS_VECTOR.LOAD_ONNX_MODEL
-- and generate embeddings in-database with VECTOR_EMBEDDING().
