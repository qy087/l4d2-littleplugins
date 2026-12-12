#pragma semicolon 1
#pragma newdecls required

#include <sdktools>

#define PLUGIN_NAME			"l4d2_map_surface_props"
#define PLUGIN_VERSION		"1.0"
#define GAMEDATA_HEADER		"//2"

#define FIX_BRUSH			1
#define FIX_DISP			2

#define BSP_HEADER_CELLS	264

/*
 * SDKCallParamsWrapper / GameDataWrapper by Forgetest (Target5150)
 * https://github.com/Target5150/MoYu_Server_Stupid_Plugins
 * source: include/@Forgetest/gamedatawrapper.inc
 */
enum struct SDKCallParamsWrapper {
	SDKType type;
	SDKPassMethod pass;
	int decflags;
	int encflags;
}

methodmap GameDataWrapper < GameData {
	public GameDataWrapper(const char[] file) {
		GameData gd = new GameData(file);
		if (!gd) SetFailState("Missing gamedata \"%s\"", file);
		return view_as<GameDataWrapper>(gd);
	}

	property GameData Super {
		public get() { return view_as<GameData>(this); }
	}

	public int GetOffset(const char[] key) {
		int offset = this.Super.GetOffset(key);
		if (offset == -1) SetFailState("Missing offset \"%s\"", key);
		return offset;
	}

	public Address GetAddress(const char[] key) {
		Address ptr = this.Super.GetAddress(key);
		if (ptr == Address_Null) SetFailState("Missing address \"%s\"", key);
		return ptr;
	}

	public Address GetMemSig(const char[] key) {
		Address ptr = this.Super.GetMemSig(key);
		if (ptr == Address_Null) SetFailState("Missing signature \"%s\"", key);
		return ptr;
	}

	public Handle CreateSDKCallOrFail(
			SDKCallType type,
			SDKFuncConfSource src,
			const char[] name,
			const SDKCallParamsWrapper[] params = {},
			int numParams = 0,
			bool hasReturnValue = false,
			const SDKCallParamsWrapper ret = {}) {
		static const char k_sSDKFuncConfSource[SDKFuncConfSource][] = { "offset", "signature", "address" };
		Handle result;
		StartPrepSDKCall(type);
		if (!PrepSDKCall_SetFromConf(this, src, name))
			SetFailState("Missing %s \"%s\"", k_sSDKFuncConfSource[src], name);
		for (int i = 0; i < numParams; ++i)
			PrepSDKCall_AddParameter(params[i].type, params[i].pass, params[i].decflags, params[i].encflags);
		if (hasReturnValue)
			PrepSDKCall_SetReturnInfo(ret.type, ret.pass, ret.decflags, ret.encflags);
		if (!(result = EndPrepSDKCall()))
			SetFailState("Failed to prep sdkcall \"%s\"", name);
		return result;
	}
}

Address 
	g_pBSPData,
	g_pPhysVar,
	g_pPhysProps,
	g_pDispTreesVar,
	g_pDispCountVar;

Handle 
	g_hSDKGetSurfaceIndex;

int 
	g_iOffsetNumTextures,
	g_iOffsetMapSurfaces,
	g_iOffsetSurfaceProps,
	g_iSurfaceStride,
	g_iOffsetDispProps,
	g_iDispTreeSize;

int 
	g_iLumpCount,
	g_iLumpEntrySize,
	g_iLumpEntrySizeAlt,
	g_iLumpEntrySizeOld,
	g_iLumpTexinfo,
	g_iLumpFaces,
	g_iLumpFacesHdr;

int 
	g_iFaceSize,
	g_iFaceOffsetTexinfo,
	g_iFaceOffsetDispinfo,
	g_iTexinfoSize,
	g_iTexinfoOffsetTexdata;

int g_iMode;
StringMap g_smTexdataIndex;
bool g_bMapStarted;

public Plugin myinfo = 
{
	name = "[L4D2] Map Surface Props",
	author = "qy087",
	description = "Rebuild map surface props on linux dedicated servers so terrain and brush surfaces get correct materials.",
	version = PLUGIN_VERSION,
	url = "https://github.com/qy087/l4d2-littleplugins",
}

public void OnPluginStart()
{
	vCheckGameDataFile();

	GameDataWrapper gd = new GameDataWrapper(PLUGIN_NAME);

	if (gd.Super.GetAddress("g_BSPData") == Address_Null)
	{
		LogMessage("[surfaceprops] not needed on this platform, skipped");
		delete gd;
		return;
	}

	g_pBSPData = gd.GetAddress("g_BSPData");
	g_pPhysVar = gd.GetAddress("physprops");
	g_pDispTreesVar = gd.GetAddress("g_pDispCollTrees");
	g_pDispCountVar = gd.GetAddress("g_DispCollTreeCount");

	g_iOffsetNumTextures = gd.GetOffset("CCollisionBSPData::numtextures");
	g_iOffsetMapSurfaces = gd.GetOffset("CCollisionBSPData::map_surfaces");
	g_iOffsetSurfaceProps = gd.GetOffset("CSurface_t::surfaceProps");
	g_iSurfaceStride = gd.GetOffset("CSurface_t::size");
	g_iOffsetDispProps = gd.GetOffset("CDispCollTree::surfaceProps");
	g_iDispTreeSize = gd.GetOffset("CDispCollTree::size");

	g_iLumpCount = gd.GetOffset("BSP::lump_count");
	g_iLumpEntrySize = gd.GetOffset("BSP::lump_entry_size");
	g_iLumpEntrySizeAlt = gd.GetOffset("BSP::lump_entry_size_alt");
	g_iLumpEntrySizeOld = gd.GetOffset("BSP::lump_entry_size_old");
	g_iLumpTexinfo = gd.GetOffset("BSP::lump_texinfo");
	g_iLumpFaces = gd.GetOffset("BSP::lump_faces");
	g_iLumpFacesHdr = gd.GetOffset("BSP::lump_faces_hdr");
	g_iFaceSize = gd.GetOffset("BSP::face_size");
	g_iFaceOffsetTexinfo = gd.GetOffset("BSP::face_offset_texinfo");
	g_iFaceOffsetDispinfo = gd.GetOffset("BSP::face_offset_dispinfo");
	g_iTexinfoSize = gd.GetOffset("BSP::texinfo_size");
	g_iTexinfoOffsetTexdata = gd.GetOffset("BSP::texinfo_offset_texdata");

	if (g_iOffsetNumTextures < 0 || g_iOffsetMapSurfaces < 0
		|| g_iOffsetSurfaceProps < 0 || g_iSurfaceStride <= 0
		|| g_iOffsetDispProps < 0 || g_iDispTreeSize <= 0
		|| g_iLumpCount <= 0 || g_iLumpEntrySize <= 0 || g_iLumpEntrySize % 4 != 0
		|| g_iLumpEntrySizeAlt <= 0 || g_iLumpEntrySizeAlt % 4 != 0
		|| g_iLumpEntrySizeOld <= 0 || g_iLumpEntrySizeOld % 4 != 0
		|| g_iLumpTexinfo < 0 || g_iLumpFaces < 0 || g_iLumpFacesHdr < 0
		|| g_iFaceSize <= 0 || g_iFaceSize % 4 != 0
		|| g_iFaceOffsetTexinfo < 0 || g_iFaceOffsetDispinfo < 0
		|| g_iTexinfoSize <= 0 || g_iTexinfoOffsetTexdata < 0
		|| g_iTexinfoOffsetTexdata % 4 != 0)
	{
		LogError("[surfaceprops] invalid gamedata offsets, skipped");
		delete gd;
		return;
	}

	static const SDKCallParamsWrapper kParams[] = {
		{ SDKType_String, SDKPass_Pointer, 0, 0 }
	};
	static const SDKCallParamsWrapper kRet = { SDKType_PlainOldData, SDKPass_Plain, 0, 0 };

	g_hSDKGetSurfaceIndex = gd.CreateSDKCallOrFail(SDKCall_Raw, SDKConf_Virtual,
		"IPhysicsSurfaceProps::GetSurfaceIndex", kParams, sizeof(kParams), true, kRet);

	delete gd;

	g_smTexdataIndex = new StringMap();


	CreateConVarHook(
		"surfaceprops_fix",
		"3",
		"Linux 症状: 冰面不滑, 坦克不丢木桩. 0 = 关闭, 1 = 修冰面不滑, 2 = 修坦克不丢木桩, 3 = 都修 "
		... "| Linux: ice not slippery, tank never throws wooden rock. 0 = off, 1 = fix ice, 2 = fix wooden rock, 3 = both",
		FCVAR_NONE,
		true, 0.0, true, 3.0,
		ConVarChanged_Cvars);
}

public void OnMapStart()
{
	g_bMapStarted = true;

	if (g_iMode & (FIX_BRUSH | FIX_DISP))
		vApply();
}


void ConVarChanged_Cvars(ConVar convar, const char[] sOldValue, const char[] sNewValue)
{
	g_iMode = convar.IntValue;

	if (g_bMapStarted && (g_iMode & (FIX_BRUSH | FIX_DISP)))
		vApply();
}

void vApply()
{
	if (g_hSDKGetSurfaceIndex == null || g_pBSPData == Address_Null || g_pPhysVar == Address_Null)
		return;

	g_pPhysProps = LoadFromAddress(g_pPhysVar, NumberType_Int32);
	if (g_pPhysProps == Address_Null)
		return;


	LogMessage("[surfaceprops] apply mode=%d (1=ground 2=terrain 3=both)", g_iMode);

	if (g_iMode & FIX_BRUSH)
		vFixBrushes();

	if (g_iMode & FIX_DISP)
		vFixDisplacements();
}

void vFixBrushes()
{
	int iNumTextures = LoadFromAddress(g_pBSPData + view_as<Address>(g_iOffsetNumTextures), NumberType_Int32);
	Address pSurfaces = LoadFromAddress(g_pBSPData + view_as<Address>(g_iOffsetMapSurfaces), NumberType_Int32);

	if (iNumTextures <= 0 || iNumTextures > 4096 || pSurfaces == Address_Null)
	{
		LogError("[surfaceprops] invalid brush surface data (numtextures=%d), skipped", iNumTextures);
		return;
	}

	char sTexture[PLATFORM_MAX_PATH], sSurfaceProp[64];
	int iUpdated = 0, iMissed = 0;

	for (int i = 0; i < iNumTextures; ++i)
	{
		Address pSurface = pSurfaces + view_as<Address>(i * g_iSurfaceStride);
		Address pName = LoadFromAddress(pSurface, NumberType_Int32);
		if (pName == Address_Null)
		{
			++iMissed;
			continue;
		}

		vReadName(pName, sTexture, sizeof(sTexture));
		if (!sTexture[0] || !ResolveProp(sTexture, sSurfaceProp, sizeof(sSurfaceProp)))
		{
			++iMissed;
			continue;
		}

		int iIndex = SDKCall(g_hSDKGetSurfaceIndex, g_pPhysProps, sSurfaceProp);
		if (iIndex < 0)
		{
			++iMissed;
			continue;
		}

		Address pProps = pSurface + view_as<Address>(g_iOffsetSurfaceProps);
		if (LoadFromAddress(pProps, NumberType_Int16) == iIndex)
			continue;

		StoreToAddress(pProps, iIndex, NumberType_Int16);
		++iUpdated;
	}

	LogMessage("[surfaceprops] brush surfaces=%d updated=%d no_material=%d",
		iNumTextures, iUpdated, iMissed);
}

void vFixDisplacements()
{
	Address pDispTrees = LoadFromAddress(g_pDispTreesVar, NumberType_Int32);
	int iDispCount = LoadFromAddress(g_pDispCountVar, NumberType_Int32);

	if (iDispCount <= 0)
		return;

	if (pDispTrees == Address_Null || iDispCount > 65536)
	{
		LogError("[surfaceprops] invalid displacement state (count=%d), skipped", iDispCount);
		return;
	}

	int iNumTextures = LoadFromAddress(g_pBSPData + view_as<Address>(g_iOffsetNumTextures), NumberType_Int32);
	Address pSurfaces = LoadFromAddress(g_pBSPData + view_as<Address>(g_iOffsetMapSurfaces), NumberType_Int32);

	if (iNumTextures <= 0 || pSurfaces == Address_Null)
	{
		LogError("[surfaceprops] invalid BSP surface data, skipped");
		return;
	}

	char sMap[64];
	GetCurrentMap(sMap, sizeof(sMap));

	char sPath[PLATFORM_MAX_PATH];
	FormatEx(sPath, sizeof(sPath), "maps/%s.bsp", sMap);

	File hFile = OpenFile(sPath, "rb", true);
	if (hFile == null)
	{
		LogError("[surfaceprops] cannot open \"%s\"", sPath);
		return;
	}

	int iLumpTexinfo, iLumpFaces, iTexinfoLen, iFacesLen;
	if (!ReadLumps(hFile, iLumpTexinfo, iTexinfoLen, iLumpFaces, iFacesLen))
	{
		LogError("[surfaceprops] \"%s\" is not a valid BSP", sPath);
		delete hFile;
		return;
	}

	if (iTexinfoLen % g_iTexinfoSize != 0 || iFacesLen % g_iFaceSize != 0)
		LogMessage("[surfaceprops] lump size not aligned (texinfo=%d, faces=%d), truncated", iTexinfoLen, iFacesLen);

	int iTexinfoCount = iTexinfoLen / g_iTexinfoSize;
	int iFaceCount = iFacesLen / g_iFaceSize;

	delete g_smTexdataIndex;
	g_smTexdataIndex = new StringMap();

	char sTexture[PLATFORM_MAX_PATH], sSurfaceProp[64], sKey[16];
	int iUpdated = 0, iMissed = 0, iBadTexdata = 0;

	for (int iFace = 0; iFace < iFaceCount; ++iFace)
	{
		int iFacePos = iLumpFaces + iFace * g_iFaceSize;

		int iDispInfo = ReadInt16At(hFile, iFacePos + g_iFaceOffsetDispinfo);
		if (iDispInfo < 0 || iDispInfo == 0xFFFF || iDispInfo >= iDispCount)
			continue;

		int iTexInfo = ReadInt16At(hFile, iFacePos + g_iFaceOffsetTexinfo);
		if (iTexInfo < 0 || iTexInfo >= iTexinfoCount)
			continue;

		int iTexData = ReadInt32At(hFile, iLumpTexinfo + iTexInfo * g_iTexinfoSize + g_iTexinfoOffsetTexdata);
		if (iTexData < 0 || iTexData >= iNumTextures)
		{
			++iBadTexdata;
			continue;
		}

		IntToString(iTexData, sKey, sizeof(sKey));

		int iIndex;
		if (!g_smTexdataIndex.GetValue(sKey, iIndex))
		{
			Address pName = LoadFromAddress(pSurfaces + view_as<Address>(iTexData * g_iSurfaceStride), NumberType_Int32);
			if (pName == Address_Null || !ResolvePropName(pName, sTexture, sizeof(sTexture))
				|| !ResolveProp(sTexture, sSurfaceProp, sizeof(sSurfaceProp)))
			{
				g_smTexdataIndex.SetValue(sKey, -1);
				++iMissed;
				continue;
			}

			iIndex = SDKCall(g_hSDKGetSurfaceIndex, g_pPhysProps, sSurfaceProp);
			g_smTexdataIndex.SetValue(sKey, iIndex);
		}

		if (iIndex < 0)
			continue;

		Address pProps = pDispTrees + view_as<Address>(iDispInfo * g_iDispTreeSize + g_iOffsetDispProps);
		if (LoadFromAddress(pProps, NumberType_Int16) == iIndex)
			continue;

		StoreToAddress(pProps, iIndex, NumberType_Int16);
		StoreToAddress(pProps + view_as<Address>(2), iIndex, NumberType_Int16);
		++iUpdated;
	}

	delete hFile;

	LogMessage("[surfaceprops] displacements=%d faces=%d updated=%d no_material=%d bad_texdata=%d",
		iDispCount, iFaceCount, iUpdated, iMissed, iBadTexdata);
}


bool ResolvePropName(Address pName, char[] sTexture, int iMaxLen)
{
	vReadName(pName, sTexture, iMaxLen);
	return sTexture[0] != '\0';
}

bool ReadLumps(File hFile, int &iLumpTexinfo, int &iTexinfoLen, int &iLumpFaces, int &iFacesLen)
{
	int aBuf[BSP_HEADER_CELLS];

	int iFileSize = 0;
	if (hFile.Seek(0, SEEK_END))
		iFileSize = hFile.Position;

	if (hFile.Seek(0, SEEK_SET) == false || hFile.Read(aBuf, BSP_HEADER_CELLS, 4) < BSP_HEADER_CELLS)
		return false;

	if (aBuf[0] != 0x50534256)
		return false;

	int iVersion = aBuf[1];
	int aFaceLumps[2];
	aFaceLumps[0] = g_iLumpFaces;
	aFaceLumps[1] = (iVersion >= 21) ? g_iLumpFacesHdr : -1;

	int aEntrySizes[3];
	int aOfsCells[3];
	int aLenCells[3];
	aEntrySizes[0] = g_iLumpEntrySize;
	aOfsCells[0] = 1;
	aLenCells[0] = 2;
	aEntrySizes[1] = g_iLumpEntrySizeAlt;
	aOfsCells[1] = 0;
	aLenCells[1] = 1;
	aEntrySizes[2] = g_iLumpEntrySizeOld;
	aOfsCells[2] = 0;
	aLenCells[2] = 1;

	for (int iPass = 0; iPass < 2; ++iPass)
	{
		bool bStrict = (iPass == 0);

		for (int iLayout = 0; iLayout < 3; ++iLayout)
		{
			int iEntrySize = aEntrySizes[iLayout];
			int iFieldCells = iEntrySize / 4;
			int iOfsCell = aOfsCells[iLayout];
			int iLenCell = aLenCells[iLayout];

			int iBaseTexinfo = 2 + g_iLumpTexinfo * iFieldCells;
			int iTexinfoOfs = aBuf[iBaseTexinfo + iOfsCell];
			int iTexinfoSize = aBuf[iBaseTexinfo + iLenCell];

			if (!IsLumpSane(iTexinfoOfs, iTexinfoSize, iFileSize, bStrict, g_iTexinfoSize))
				continue;

			for (int k = 0; k < 2; ++k)
			{
				if (aFaceLumps[k] < 0)
					continue;

				int iBase = 2 + aFaceLumps[k] * iFieldCells;
				int iFacesOfs = aBuf[iBase + iOfsCell];
				int iFacesSize = aBuf[iBase + iLenCell];

				if (!IsLumpSane(iFacesOfs, iFacesSize, iFileSize, bStrict, g_iFaceSize))
					continue;

				iLumpTexinfo = iTexinfoOfs;
				iTexinfoLen = iTexinfoSize;
				iLumpFaces = iFacesOfs;
				iFacesLen = iFacesSize;

				LogMessage("[surfaceprops] BSP version=%d entry=%d texinfo=(%d,%d) faces=(%d,%d,%d)%s",
					iVersion, iEntrySize, iTexinfoOfs, iTexinfoSize, aFaceLumps[k], iFacesOfs, iFacesSize,
					bStrict ? "" : " relaxed");
				return true;
			}
		}
	}

	LogError("[surfaceprops] no valid lump table (version=%d size=%d) head=(%d,%d,%d,%d) (%d,%d,%d,%d)",
		iVersion, iFileSize, aBuf[2], aBuf[3], aBuf[4], aBuf[5], aBuf[6], aBuf[7], aBuf[8], aBuf[9]);
	return false;
}

bool IsLumpSane(int iOfs, int iLen, int iFileSize, bool bStrict, int iRecordSize)
{
	if (iOfs <= 0 || iLen <= 0 || iLen > 0x4000000)
		return false;

	if (iFileSize > 0 && iOfs + iLen > iFileSize)
		return false;

	if (bStrict && iLen % iRecordSize != 0)
		return false;

	return true;
}

int ReadInt16At(File hFile, int iPos)
{
	int aBuf[1];
	if (hFile.Seek(iPos, SEEK_SET) == false)
		return -1;
	if (hFile.Read(aBuf, 1, 2) != 1)
		return -1;

	return aBuf[0] & 0xFFFF;
}

int ReadInt32At(File hFile, int iPos)
{
	int aBuf[1];
	if (hFile.Seek(iPos, SEEK_SET) == false)
		return -1;
	if (hFile.Read(aBuf, 1, 4) != 1)
		return -1;

	return aBuf[0];
}

void vReadName(Address pName, char[] sBuffer, int iMaxLen)
{
	int i = 0;
	char c = LoadFromAddress(pName, NumberType_Int8);

	while (c && i < iMaxLen - 1)
	{
		sBuffer[i] = c;
		++i;
		c = LoadFromAddress(pName + view_as<Address>(i), NumberType_Int8);
	}
	sBuffer[i] = '\0';

	ReplaceString(sBuffer, iMaxLen, "\\", "/");
	vToLower(sBuffer);
}

/*
 * VMT patch expansion (LoadVmt / vExpandPatch / vApplyPatchKeys / vInsertKeys):
 * approach inspired by l4d_fix_linux_surface; implementation and naming are our own.
 * https://github.com/Target5150/MoYu_Server_Stupid_Plugins
 */
bool ResolveProp(const char[] sTexture, char[] sSurfaceProp, int iMaxLen)
{
	char sPath[PLATFORM_MAX_PATH];
	FormatEx(sPath, sizeof(sPath), "materials/%s.vmt", sTexture);

	KeyValues hKv = new KeyValues("");
	hKv.JumpToKey("vmt", true);

	sSurfaceProp[0] = '\0';
	if (LoadVmt(hKv, sPath))
		hKv.GetString("$surfaceprop", sSurfaceProp, iMaxLen);

	delete hKv;

	return sSurfaceProp[0] != '\0';
}

bool LoadVmt(KeyValues hKv, const char[] sPath)
{
	if (!hKv.ImportFromFile(sPath))
		return false;

	vExpandPatch(hKv);
	return true;
}

void vExpandPatch(KeyValues hKv)
{
	char sSection[64];
	KeyValues hPatches = new KeyValues("");

	int iDepth = 0;
	while (iDepth < 10 && hKv.GetSectionName(sSection, sizeof(sSection)) && StrEqual(sSection, "patch", false))
	{
		vApplyPatchKeys(hKv, hPatches);
		hPatches.Import(hKv);

		char sParent[PLATFORM_MAX_PATH];
		hKv.GetString("include", sParent, sizeof(sParent));
		if (!sParent[0])
			hKv.GetString("$include", sParent, sizeof(sParent));
		hKv.DeleteKey("include");
		hKv.DeleteKey("$include");
		if (!sParent[0])
		{
			LogError("[surfaceprops] VMT patch file without include, skipped");
			break;
		}

		vFixPath(sParent, sizeof(sParent));

		hKv.DeleteThis();
		hKv.JumpToKey("vmt", true);
		if (!hKv.ImportFromFile(sParent))
		{
			LogError("[surfaceprops] cannot import \"%s\"", sParent);
			break;
		}

		++iDepth;
	}

	vApplyPatchKeys(hKv, hPatches);
	delete hPatches;
}

void vApplyPatchKeys(KeyValues hKv, KeyValues hPatches)
{
	if (hPatches.JumpToKey("insert"))
	{
		vInsertKeys(hKv, hPatches, false);
		hPatches.GoBack();
	}

	if (hPatches.JumpToKey("replace"))
	{
		vInsertKeys(hKv, hPatches, true);
		hPatches.GoBack();
	}
}

void vInsertKeys(KeyValues hDest, KeyValues hSrc, bool bOnlyExisting)
{
	if (!hSrc.GotoFirstSubKey(false))
		return;

	char sName[128], sValue[512];

	do
	{
		hSrc.GetSectionName(sName, sizeof(sName));
		if (!hDest.JumpToKey(sName, !bOnlyExisting))
			continue;

		switch (hSrc.GetDataType(NULL_STRING))
		{
			case KvData_String:
			{
				hSrc.GetString(NULL_STRING, sValue, sizeof(sValue));
				hDest.SetString(NULL_STRING, sValue);
			}
			case KvData_Int, KvData_Ptr:
			{
				hDest.SetNum(NULL_STRING, hSrc.GetNum(NULL_STRING));
			}
			case KvData_Float:
			{
				hDest.SetFloat(NULL_STRING, hSrc.GetFloat(NULL_STRING));
			}
		}

		hDest.GoBack();
	}
	while (hSrc.GotoNextKey(false));

	hSrc.GoBack();

	if (bOnlyExisting && hDest.GotoFirstSubKey(true))
	{
		do
		{
			hDest.GetSectionName(sName, sizeof(sName));
			if (!hSrc.JumpToKey(sName))
				continue;

			if (hSrc.GetDataType(NULL_STRING) != KvData_None)
				vInsertKeys(hDest, hSrc, bOnlyExisting);

			hSrc.GoBack();
		}
		while (hDest.GotoNextKey(true));

		hDest.GoBack();
	}
}

void vFixPath(char[] sPath, int iMaxLen)
{
	ReplaceString(sPath, iMaxLen, "\\", "/");
	vToLower(sPath);

	if (StrContains(sPath, "materials/", false) != 0)
	{
		char sTemp[PLATFORM_MAX_PATH];
		FormatEx(sTemp, sizeof(sTemp), "materials/%s", sPath);
		strcopy(sPath, iMaxLen, sTemp);
	}

	if (!EndsWith(sPath, ".vmt"))
		StrCat(sPath, iMaxLen, ".vmt");
}

void vToLower(char[] sText)
{
	for (int i = 0; sText[i] != '\0'; ++i)
	{
		if (sText[i] >= 'A' && sText[i] <= 'Z')
			sText[i] = sText[i] + ('a' - 'A');
	}
}

bool EndsWith(const char[] sText, const char[] sSuffix)
{
	int iLength = strlen(sText), iSuffixLength = strlen(sSuffix);
	return iLength >= iSuffixLength && StrEqual(sText[iLength - iSuffixLength], sSuffix);
}

/*
 * CreateConVarHook by Forgetest (Target5150)
 * https://github.com/Target5150/MoYu_Server_Stupid_Plugins
 */
stock ConVar CreateConVarHook(const char[] name,
	const char[] defaultValue,
	const char[] description="",
	int flags=0,
	bool hasMin=false, float min=0.0,
	bool hasMax=false, float max=0.0,
	ConVarChanged callback)
{
	ConVar cv = CreateConVar(name, defaultValue, description, flags, hasMin, min, hasMax, max);

	Call_StartFunction(INVALID_HANDLE, callback);
	Call_PushCell(cv);
	Call_PushNullString();
	Call_PushNullString();
	Call_Finish();

	cv.AddChangeHook(callback);

	return cv;
}

void vCheckGameDataFile()
{
	char sPath[PLATFORM_MAX_PATH], sLine[16];
	BuildPath(Path_SM, sPath, sizeof(sPath), "gamedata/%s.txt", PLUGIN_NAME);

	File hFile = OpenFile(sPath, "r", false);
	if (hFile != null)
	{
		bool bUpToDate = hFile.ReadLine(sLine, sizeof(sLine)) && StrEqual(sLine, GAMEDATA_HEADER);
		delete hFile;

		if (bUpToDate)
			return;
	}

	hFile = OpenFile(sPath, "w", false);
	if (hFile == null)
	{
		LogError("[surfaceprops] cannot write \"%s\"", sPath);
		return;
	}

	hFile.WriteLine(GAMEDATA_HEADER);
	hFile.WriteLine("\"Games\"");
	hFile.WriteLine("{");
	hFile.WriteLine("	\"left4dead2\"");
	hFile.WriteLine("	{");
	hFile.WriteLine("		\"Addresses\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"g_BSPData\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_BSPData\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"physprops\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"physprops\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_pDispCollTrees\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_pDispCollTrees\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_DispCollTreeCount\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_DispCollTreeCount\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("");
	hFile.WriteLine("		\"Signatures\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"g_BSPData\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_BSPData\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"physprops\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@physprops\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_pDispCollTrees\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_pDispCollTrees\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_DispCollTreeCount\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_DispCollTreeCount\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("");
	hFile.WriteLine("		\"Offsets\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"CCollisionBSPData::numtextures\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"580\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CCollisionBSPData::map_surfaces\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"588\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CSurface_t::surfaceProps\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"4\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CSurface_t::size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"8\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CDispCollTree::surfaceProps\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"108\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CDispCollTree::size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"244\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"IPhysicsSurfaceProps::GetSurfaceIndex\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"4\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_count\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"64\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"16\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size_alt\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"16\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size_old\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"8\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_texinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"6\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_faces\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"7\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_faces_hdr\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"58\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"56\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_offset_texinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"10\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_offset_dispinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"12\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::texinfo_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"72\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::texinfo_offset_texdata\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"68\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("	}");
	hFile.WriteLine("}");

	FlushFile(hFile);
	delete hFile;
}
