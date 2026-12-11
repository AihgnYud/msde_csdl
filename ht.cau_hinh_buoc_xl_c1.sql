-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'ht')
BEGIN
    EXEC('CREATE SCHEMA ht');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[ht].[cau_hinh_buoc_xl_c1]') AND type in (N'U'))
BEGIN
-- Bước xử lý tại đơn vị cấp 1, theo từng nhóm giao dịch sẽ qua các bộ phận khác nhau
    CREATE TABLE ht.cau_hinh_buoc_xl_c1 (        
        [id]                SMALLINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_ht_cau_hinh_buoc_xl_c1] PRIMARY KEY,
        [loai_giao_dich_id] SMALLINT NOT NULL,
        [thu_tu_buoc]       SMALLINT NOT NULL,
        [ten_buoc]          NVARCHAR(150) NOT NULL,
        [bo_phan_id]        INT NOT NULL,        
        [ghi_chu]           NVARCHAR(150) NULL,
        [trang_thai]        TINYINT NOT NULL CONSTRAINT [DF_ht_ch_bxl_c1_tt] DEFAULT (1), -- 1: Hoạt động, 0: Khóa              
        -- Quản lý dữ liệu hệ thống (Audit Fields)
        [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        [created_by]                int NULL,                              -- ID người tạo
        [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
        [updated_by]                int NULL,                              -- ID người sửa
        [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
        [deleted_by]                int NULL,                              -- ID người xóa mềm
        [is_deleted]                BIT NOT NULL DEFAULT 0,                  -- 0: Dùng, 1: Xóa mềm                
        CONSTRAINT [FK_ht_ch_bxl_c1_loai_gd]
            FOREIGN KEY ([loai_giao_dich_id]) REFERENCES [dm].[loai_giao_dich] ([id]),
        CONSTRAINT [FK_ht_ch_bxl_c1_bo_phan]
            FOREIGN KEY ([bo_phan_id]) REFERENCES [dm].[bo_phan] ([id]),
        CONSTRAINT [CK_ht_ch_bxl_c1_thu_tu] CHECK ([thu_tu_buoc] > 0)
    );
END
GO
--SET IDENTITY_INSERT ht.cau_hinh_buoc_xl_c1 ON;


--SET IDENTITY_INSERT ht.cau_hinh_buoc_xl_c1 OFF;
GO

