/***********************************************************************/
/**  Floating Damage Numbers [Remastered] - core (detection + classification)
/**  Hooks W3DamageManager.ProcessAction, keeps ONLY damage that Geralt
/**  deals to hostile enemies, classifies it, and hands it to dmn_display.ws.
/**  Prefix: DMN / dmn_
/***********************************************************************/

enum EDMN_HitKind
{
	DMN_Normal,
	DMN_Crit,
	DMN_Sign,        // fallback when the sign type is unknown
	DMN_SignAard,
	DMN_SignIgni,
	DMN_SignYrden,
	DMN_SignQuen,
	DMN_Bomb,
	DMN_Bolt,
	DMN_DoT,         // other / unknown damage over time
	DMN_DotBleed,
	DMN_DotBurn,
	DMN_DotPoison
}

// Hard filter: true only when the player is the attacker and the victim is a
// living-or-just-killed hostile actor that is not the player. Damage Geralt
// receives never passes (attacker is then not the player).
function DMN_IsOurDamage( act : W3DamageAction ) : bool
{
	var victim : CActor;

	if ( !act || !thePlayer )
		return false;

	if ( act.attacker != thePlayer )
		return false;

	victim = (CActor)act.victim;
	if ( !victim || victim == thePlayer )
		return false;

	return victim.GetAttitude( thePlayer ) == AIA_Hostile;
}

// Is this kind one of the damage-over-time kinds?
function DMN_IsDoTKind( kind : EDMN_HitKind ) : bool
{
	return kind == DMN_DoT || kind == DMN_DotBleed || kind == DMN_DotBurn || kind == DMN_DotPoison;
}

// Order: DoT, Sign, bomb, crossbow, critical, normal.
function DMN_Classify( act : W3DamageAction ) : EDMN_HitKind
{
	var effect : CBaseGameplayEffect;

	effect = (CBaseGameplayEffect)act.causer;

	if ( act.IsDoTDamage() )
	{
		if ( effect )
		{
			switch ( effect.GetEffectType() )
			{
				case EET_Bleeding:
				case EET_Bleeding1:
				case EET_Bleeding2:
				case EET_Bleeding3:
					return DMN_DotBleed;
				case EET_Burning:
					return DMN_DotBurn;
				case EET_Poison:
				case EET_PoisonCritical:
					return DMN_DotPoison;
			}
		}
		return DMN_DoT;
	}

	if ( act.IsActionWitcherSign() || ( effect && effect.IsSignEffect() ) )
	{
		switch ( act.GetSignType() )
		{
			case ST_Aard:  return DMN_SignAard;
			case ST_Igni:  return DMN_SignIgni;
			case ST_Yrden: return DMN_SignYrden;
			case ST_Quen:  return DMN_SignQuen;
		}
		return DMN_Sign;
	}

	if ( (W3Petard)act.causer )
		return DMN_Bomb;

	if ( (W3BoltProjectile)act.causer )
		return DMN_Bolt;

	if ( act.IsCriticalHit() )
		return DMN_Crit;

	return DMN_Normal;
}

@wrapMethod(W3DamageManager)
function ProcessAction( act : W3DamageAction )
{
	var ours : bool;

	// Decide before the vanilla code runs (the victim may die during it).
	ours = DMN_IsOurDamage( act );

	wrappedMethod( act );

	if ( !ours || !act )
		return;

	if ( act.GetSimulateOnly() || act.GetUnderwaterDisplayDamageHack() || !act.DealtDamage() )
		return;

	DMN_Report( (CActor)act.victim, DMN_Classify( act ), act.GetDamageDealt() );
}
