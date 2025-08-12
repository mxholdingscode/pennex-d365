
USE AxDB
DECLARE  @vSyncTCASNTableNumber INT	
DECLARE  @vSyncTCLINEOrdersTableNumber INT	
DECLARE @SHIPMENTNUMBER NVARCHAR(10)
DECLARE @DataAreaID NVARCHAR(4)

DECLARE @OrderCount INT
DECLARE @OrderRecID BIGINT

SET @SHIPMENTNUMBER = '00064'
SET @DataAreaID = 'USMF'

	
DECLARE @ShipmentRecID BIGINT
SELECT @vSyncTCASNTableNumber = TABLEID FROM dbo.SQLDICTIONARY WHERE FIELDID = 0 AND SQLNAME = N'TCASNTABLE'
SELECT @vSyncTCLINEOrdersTableNumber = TABLEID FROM dbo.SQLDICTIONARY WHERE FIELDID = 0 AND SQLNAME = N'TCASNLINE'

	DECLARE @VSIASNTABLERECID BIGINT
	DECLARE @VSIASNLINERECID BIGINT
	
	
	
	EXEC ACCGetStartRecID @vSyncTCASNTableNumber, 1, @VSIASNTABLERECID OUTPUT

INSERT INTO TCASNTable 
	(DATAAREAID,
	 SHIPMENTNO,
	 ASNID,
	 CUSTOMERACCOUNT,
	 SHIPDATE,
	 ROUTINGNUMBER,
	 CARRIERBL,
	 TOTALWEIGHT,
	 CARRIERCODE,
	 PAYMENTMETHOD,
	 TRAILERNUMBER,
	 TRACKINGNUMBER,
	 DELIVERYMODE,
	 RECID) select top 1 WMSShipment.DATAAREAID, 
			WMSShipment.SHIPMENTID,
			WMSShipment.SHIPMENTID,
			SALESTABLE.CustAccount, 
			WMSShipment.SHIPPINGDATETIME, 
			'R123', 
			SalesTable.SALESID, 
			100.0,
			'UPC', 
			SalesTable.PAYMMODE, 
			'T123', 
			'T123', 
			WMSOrder.DlvMode,
			@VSIASNTABLERECID
			from WMSShipment inner join WMSORDERTRANS on WMSShipment.SHIPMENTID = WMSOrderTrans.ShipmentId AND WMSShipment.DATAAREAID = WMSORDERTRANS.DATAAREAID
				inner join WMSOrder on WMSOrderTrans.orderID = WMSOrder.OrderId AND WMSORderTrans.DATAAREAID = WMSOrder.DATAAREAID
				inner join SalesTable on WMSOrder.InventTransRefId = SalesTable.SalesId AND WMSOrder.DATAAREAID = SalesTable.DATAAREAID
				where WMSShipment.ShipmentID = @SHIPMENTNUMBER  AND WMSShipment.DATAAREAID = @DataAreaID

SELECT @OrderCount = COUNT(*) FROM WMSOrderTrans where WMSOrderTrans.ShipmentId = @SHIPMENTNUMBER and WMSORderTrans.DATAAREAID = @DataAreaID

EXEC ACCGetStartRecID @vSyncTCLINEOrdersTableNumber, 1, @VSIASNLINERECID OUTPUT

SET @OrderRecID = @VSIASNLINERECID

INSERT INTO TCASNLINE
	(ShipmentNumber,
	 ASNID,
	 SSCCCODE,
	 SONO,
	 ITEM,
	 INVENTTRANSID,
	 QTY,
	 RECID,
	 DATAAREAID)
	SELECT WMSORderTrans.ShipmentID, 
	WMSORderTrans.ShipmentID,
	CAST(@ORderRecID + row_number() over (order by WMSORder.recid) as nvarchar(20)),
	WMSORder.inventTransRefID,
	WMSOrder.itemid,
	WMSOrder.INVENTTRANSID,
	WMSOrder.qty,
	@ORderRecID + row_number() over (order by WMSORder.recid),
	WMSORderTrans.DATAAREAID
	from WMSORder inner join WMSORderTrans on WMSORder.OrderID = WMSORderTrans.OrderID and WMSORder.DATAAREAID = WMSORderTrans.DataAreaID
	where WMSOrderTrans.Shipmentid = @SHIPMENTNUMBER and WMSOrderTrans.dataareaid = @DataAreaID


EXEC Accellos_Create_Shipment @SHIPMENTNUMBER, @DataAreaID