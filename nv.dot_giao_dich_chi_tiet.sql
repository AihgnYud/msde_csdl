-- 1. Tạo Schema nv (Nghiệp vụ) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'nv')
BEGIN
    EXEC('CREATE SCHEMA nv');
END
GO
-- 2. Tạo Bảng nv.dot_giao_dich_chi_tiet
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[nv].[dot_giao_dich_chi_tiet]') AND type in (N'U'))
BEGIN
    CREATE TABLE [nv].[dot_giao_dich_chi_tiet] (
        [id]              BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_nv_dgd_chi_tiet] PRIMARY KEY,
        [dot_giao_dich_id] BIGINT NOT NULL,                -- ID đợt giao dịch
        [ho_so_id]        BIGINT NOT NULL,                -- ID hồ sơ ở bảng hồ sơ gốc

        -- Kết quả xử lý của hồ sơ trong đợt này
        -- Quy ước: 1 = Chờ xử lý/Hiệu lực, 2 = Từ chối, 3 = Chấp nhận/Duyệt, 4 = Trả lại
        [ket_qua_xu_ly]   TINYINT NOT NULL CONSTRAINT [DF_nv_dgd_ct_ket_qua] DEFAULT (1),
        [ly_do_tu_choi]   NVARCHAR(250) NULL,
        [nguoi_xu_ly_id]  INT NULL,
        [thoi_gian_xu_ly] DATETIMEOFFSET NULL,
        [ghi_chu]         NVARCHAR(250) NULL,

        [trang_thai]      TINYINT NOT NULL CONSTRAINT [DF_nv_dgd_ct_trang_thai] DEFAULT (1), -- 1: Hoạt động, 0: Khóa

        -- Quản lý dữ liệu hệ thống (Audit Fields)
        [created_at]      DATETIMEOFFSET NOT NULL CONSTRAINT [DF_nv_dgd_ct_created_at] DEFAULT SYSDATETIMEOFFSET(),
        [created_by]      INT NULL,                         -- ID người tạo
        [updated_at]      DATETIMEOFFSET NULL,                -- Thời điểm sửa
        [updated_by]      INT NULL,                         -- ID người sửa
        [deleted_at]      DATETIMEOFFSET NULL,                -- Thời điểm xóa mềm
        [deleted_by]      INT NULL,                         -- ID người xóa mềm
        [is_deleted]      BIT NOT NULL CONSTRAINT [DF_nv_dgd_ct_is_deleted] DEFAULT (0),    -- 0: Dùng, 1: Xóa mềm

        CONSTRAINT [FK_nv_dgd_chi_tiet_dot]
            FOREIGN KEY ([dot_giao_dich_id]) REFERENCES [nv].[dot_giao_dich] ([id]),
        CONSTRAINT [CK_nv_dgd_chi_tiet_ket_qua]
            CHECK ([ket_qua_xu_ly] IN (1, 2, 3, 4)),
        CONSTRAINT [CK_nv_dgd_chi_tiet_trang_thai]
            CHECK ([trang_thai] IN (0, 1))
    );

    -- 1 hồ sơ chỉ nằm 1 lần trong cùng 1 đợt đang hoạt động và chưa xóa mềm
    CREATE UNIQUE INDEX [UX_nv_dgd_chi_tiet_dot_hoso]
        ON [nv].[dot_giao_dich_chi_tiet] ([dot_giao_dich_id], [ho_so_id])
        WHERE [is_deleted] = 0 AND [trang_thai] = 1;

    -- Phục vụ lấy danh sách hồ sơ theo đợt và lọc/đếm theo kết quả xử lý
    CREATE INDEX [IX_nv_dgd_chi_tiet_dot_ket_qua]
        ON [nv].[dot_giao_dich_chi_tiet] ([dot_giao_dich_id], [ket_qua_xu_ly], [trang_thai])
        INCLUDE ([ho_so_id], [nguoi_xu_ly_id], [thoi_gian_xu_ly])
        WHERE [is_deleted] = 0;

    -- Tra cứu 1 hồ sơ đã đi qua những đợt giao dịch nào
    CREATE INDEX [IX_nv_dgd_chi_tiet_ho_so]
        ON [nv].[dot_giao_dich_chi_tiet] ([ho_so_id], [dot_giao_dich_id])
        INCLUDE ([ket_qua_xu_ly], [trang_thai])
        WHERE [is_deleted] = 0;
End




