-- 1. Tạo Schema dm (Danh mục) nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = N'ht')
BEGIN
    EXEC('CREATE SCHEMA ht');
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[ht].[cau_hinh_luong_gd]') AND type in (N'U'))
BEGIN
    CREATE TABLE ht.cau_hinh_luong_gd (        
        id int IDENTITY(1,1) PRIMARY KEY,
        -- Trước mắt chỉ cấu hình đơn vị cấp 2 (đơn vị thuộc nhánh nào thì theo kiểu luồng đó)
        [don_vi_id]              int not NULL,
        --liên kết với bảng dm.loai_giao_dich qua nhom để xác định giao dịch này thuộc luồng nào
        [nhom_giao_dich] VARCHAR(20) NOT NULL,
        -- Kiểu luồng: 0 là tuần tự, 1 là không tuần tự (khi là không tuần tự thì cho phép cấp 3 lên thẳng cấp 1)
         [kieu_luong] TINYINT NOT NULL DEFAULT (0),        
        [trang_thai]    TINYINT NOT NULL DEFAULT 1,         -- 1: Hoạt động, 0: Khóa      
        -- Quản lý dữ liệu hệ thống (Audit Fields)
        [created_at]                DATETIMEOFFSET NOT NULL DEFAULT SYSDATETIMEOFFSET(),
        [created_by]                int NULL,                              -- ID người tạo
        [updated_at]                DATETIMEOFFSET NULL,                      -- Thời điểm sửa
        [updated_by]                int NULL,                              -- ID người sửa
        [deleted_at]                DATETIMEOFFSET NULL,                      -- Thời điểm xóa mềm
        [deleted_by]                int NULL,                              -- ID người xóa mềm
        [is_deleted]                BIT NOT NULL DEFAULT 0,                  -- 0: Dùng, 1: Xóa mềm                
        CONSTRAINT UQ_cau_hinh_luong_gd UNIQUE (don_vi_id, [nhom_giao_dich])
    );
END
GO
--SET IDENTITY_INSERT ht.cau_hinh_luong_gd ON;


--SET IDENTITY_INSERT ht.cau_hinh_luong_gd OFF;
GO

