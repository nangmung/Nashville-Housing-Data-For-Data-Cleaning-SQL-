
/*
			Data Cleaning Project
			(Nashville Housing)

*/

--  Showing all the data 
SELECT * 
FROM Projects.dbo.NashvilleHousing

--		Standardize Date Format
--	Changing the Datetime into Date for SaleDate Column
SELECT SaleDate, CONVERT(Date, SaleDate) AS SaleDateNew
FROM Projects.dbo.NashvilleHousing

--	This update query doesn't update the data
UPDATE NashvilleHousing
SET SaleDate = CONVERT(Date, SaleDate)

--	Proper Way to update it (Option 1)
ALTER TABLE NashvilleHousing
ALTER COLUMN SaleDate DATE;

-- (Option 2)
ALTER TABLE NashvilleHousing
ADD SaleDateConverted DATE;

UPDATE NashvilleHousing
SET SaleDateConverted = CONVERT(Date, SaleDate);

--		Populate Property Address data

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM Projects.dbo.NashvilleHousing a
JOIN Projects.dbo.NashvilleHousing b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM Projects.dbo.NashvilleHousing a
JOIN Projects.dbo.NashvilleHousing b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null

--		Breaking out Address into Individual Columns (Address, City, State)
SELECT *
FROM Projects.dbo.NashvilleHousing

SELECT 
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) AS PTAdress
,SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) AS PTCity
FROM Projects.dbo.NashvilleHousing

ALTER TABLE NashvilleHousing
ADD PropertySplitAddress Nvarchar(255);

UPDATE NashvilleHousing
SET PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)

ALTER TABLE NashvilleHousing
ADD PropertySplitCity Nvarchar(255);

UPDATE NashvilleHousing
SET PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress))


SELECT OwnerAddress
FROM Projects.dbo.NashvilleHousing

--		PARSENAME only work with . not ,
SELECT 
PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 3)
,PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 2)
,PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 1)
FROM Projects.dbo.NashvilleHousing

ALTER TABLE NashvilleHousing
ADD OwnerSplitAddress Nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 3)

ALTER TABLE NashvilleHousing
ADD OwnerSplitCity Nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 2)

ALTER TABLE NashvilleHousing
ADD OwnerSplitState Nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',' , '.' ), 1)

--		Chang Y and N to Yes and No in "Sold As Vacant" Field

SELECT DISTINCT(SoldAsVacant), Count(SoldAsVacant)
FROM Projects.dbo.NashvilleHousing
GROUP BY SoldAsVacant
ORDER BY 2

SELECT SoldAsVacant
, CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	   WHEN SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END
FROM Projects.dbo.NashvilleHousing

UPDATE NashvilleHousing
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	   WHEN SoldAsVacant = 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END


--		Remove Duplicates
--	Finding Duplicate Using CTE
SELECT *
FROM Projects.dbo.NashvilleHousing

WITH RowNumCTE AS(
SELECT *,
	ROW_NUMBER() OVER (
	 PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
	 ORDER BY UniqueID
	) AS row_num
FROM Projects.dbo.NashvilleHousing
)
SELECT *
FROM RowNumCTE
WHERE row_num > 1;

-- Removing Duplicate Using CTE
WITH RowNumCTE AS(
SELECT *,
	ROW_NUMBER() OVER (
	 PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
	 ORDER BY UniqueID
	) AS row_num
FROM Projects.dbo.NashvilleHousing
)
DELETE
FROM RowNumCTE
WHERE row_num > 1;


--		Delete Unused Columns

SELECT *
FROM Projects.dbo.NashvilleHousing

ALTER TABLE NashvilleHousing
DROP COLUMN OwnerAddress, PropertyAddress;

ALTER TABLE NashvilleHousing
DROP COLUMN SaleDate;


